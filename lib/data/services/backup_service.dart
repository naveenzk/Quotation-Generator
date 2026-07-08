import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';
import '../repositories/quotation_repository.dart';
import 'image_service.dart';

/// Counts of what a [BackupService.mergeBackup] call actually added.
class MergeSummary {
  const MergeSummary({
    required this.categories,
    required this.products,
    required this.quotations,
  });

  final int categories;
  final int products;
  final int quotations;
}

/// Local backup & restore.
///
/// A backup is a folder containing the SQLite database file plus the entire
/// images directory, stamped with the backup time.
class BackupService {
  BackupService(this._db, this._images);

  final AppDatabase _db;
  final ImageService _images;

  // "SQLite format 3" followed by a single 0x00 byte — the fixed 16-byte
  // magic header every SQLite database file starts with.
  static final List<int> _sqliteMagic = [
    ...'SQLite format 3'.codeUnits,
    0,
  ];

  Future<File> _databaseFile() async {
    final docs = await getApplicationDocumentsDirectory();
    return File(p.join(docs.path, 'quotation_generator.sqlite'));
  }

  /// Replaces [dbFile] with [source], validating the source looks like a
  /// real SQLite database first, keeping a safety copy of whatever was live
  /// beforehand, and copying to a temp file + rename rather than overwriting
  /// [dbFile] directly — so a crash/disk-full/lock partway through a restore
  /// can't leave the live database itself truncated with no way back.
  Future<void> _replaceDbFileSafely(File source, File dbFile) async {
    if (!await source.exists()) {
      throw Exception('File not found');
    }
    final size = await source.length();
    if (size < 16) {
      throw Exception('Selected file is empty or not a valid backup');
    }
    final raf = await source.open();
    final header = await raf.read(16);
    await raf.close();
    var isSqlite = true;
    for (var i = 0; i < 16; i++) {
      if (header[i] != _sqliteMagic[i]) {
        isSqlite = false;
        break;
      }
    }
    if (!isSqlite) {
      throw Exception('Selected file is not a valid SQLite database');
    }

    if (await dbFile.exists()) {
      await dbFile.copy('${dbFile.path}.pre_restore_backup');
    }

    final tmp = File('${dbFile.path}.tmp_restore');
    await source.copy(tmp.path);
    if (await tmp.length() != size) {
      await tmp.delete();
      throw Exception('Restore failed: copied file was incomplete');
    }
    if (await dbFile.exists()) await dbFile.delete();
    await tmp.rename(dbFile.path);
  }

  /// Creates a backup under [targetDir]; returns the created folder path.
  Future<Result<String>> createBackup(String targetDir) => guard(() async {
        final stamp = DateTime.now()
            .toIso8601String()
            .replaceAll(':', '-')
            .split('.')
            .first;
        final backupDir =
            Directory(p.join(targetDir, 'Quotation_Generator_Backup_$stamp'));
        await backupDir.create(recursive: true);

        // Flush WAL so the copied file is complete, then copy.
        await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
        final dbFile = await _databaseFile();
        if (!await dbFile.exists()) {
          throw Exception('Database file not found');
        }
        await dbFile.copy(p.join(backupDir.path, 'quotation_generator.sqlite'));

        final imagesDir = await _images.imagesDirectory();
        final targetImages = Directory(p.join(backupDir.path, 'images'));
        await targetImages.create(recursive: true);
        await for (final entity in imagesDir.list()) {
          if (entity is File) {
            await entity
                .copy(p.join(targetImages.path, p.basename(entity.path)));
          }
        }
        return backupDir.path;
      });

  /// Restores a backup folder created by [createBackup].
  /// The app must be restarted afterwards.
  Future<Result<void>> restoreBackup(String backupDirPath) => guard(() async {
        final backupDb =
            File(p.join(backupDirPath, 'quotation_generator.sqlite'));
        if (!await backupDb.exists()) {
          throw Exception(
              'Selected folder is not a valid Quotation Generator backup '
              '(quotation_generator.sqlite not found)');
        }

        // Close current connections and swap the file.
        await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
        await _db.close();

        final dbFile = await _databaseFile();
        await _replaceDbFileSafely(backupDb, dbFile);

        // Remove stale WAL/SHM from the previous database.
        for (final suffix in ['-wal', '-shm']) {
          final f = File('${dbFile.path}$suffix');
          if (await f.exists()) await f.delete();
        }

        // Restore should leave the images directory matching the backup
        // exactly — clear out anything not part of the backup first so
        // repeated restores across different backups don't accumulate
        // orphaned images from prior generations indefinitely.
        final imagesDir = await _images.imagesDirectory();
        final backupImages = Directory(p.join(backupDirPath, 'images'));
        final backupNames = <String>{};
        if (await backupImages.exists()) {
          await for (final entity in backupImages.list()) {
            if (entity is File) {
              backupNames.add(p.basename(entity.path));
            }
          }
        }
        if (await imagesDir.exists()) {
          await for (final entity in imagesDir.list()) {
            if (entity is File && !backupNames.contains(p.basename(entity.path))) {
              await entity.delete();
            }
          }
        }
        if (await backupImages.exists()) {
          await for (final entity in backupImages.list()) {
            if (entity is File) {
              await entity
                  .copy(p.join(imagesDir.path, p.basename(entity.path)));
            }
          }
        }
      });

  /// Adds everything from a backup folder into the *current* database
  /// without deleting or overwriting anything already here — for handing
  /// your catalog/quotations to someone else while keeping their existing
  /// data intact. Categories are matched by name and products by product
  /// code (existing ones are kept as-is); quotations are always added, with
  /// their number suffixed if it collides with one that already exists.
  /// Company profile and settings are never touched by a merge.
  Future<Result<MergeSummary>> mergeBackup(String backupDirPath) =>
      guard(() async {
        final backupDbFile =
            File(p.join(backupDirPath, 'quotation_generator.sqlite'));
        if (!await backupDbFile.exists()) {
          throw Exception(
              'Selected folder is not a valid Quotation Generator backup '
              '(quotation_generator.sqlite not found)');
        }
        final backupImagesDir = Directory(p.join(backupDirPath, 'images'));

        // Read from a throwaway copy rather than the backup file itself, so
        // opening it (which may run drift's migration machinery) can never
        // alter the backup folder the user is about to hand someone else.
        final tempDir = await getTemporaryDirectory();
        final tempDbPath = p.join(tempDir.path,
            'merge_${DateTime.now().microsecondsSinceEpoch}.sqlite');
        await backupDbFile.copy(tempDbPath);
        final otherDb = AppDatabase.forTesting(NativeDatabase(File(tempDbPath)));

        try {
          final imageCache = <String, String>{};
          Future<String> copyImage(String storedPath) async {
            if (storedPath.isEmpty) return '';
            final basename = p.basename(storedPath);
            final cached = imageCache[basename];
            if (cached != null) return cached;
            final source = File(p.join(backupImagesDir.path, basename));
            if (!await source.exists()) return '';
            final newPath = await _images.importImage(source.path);
            imageCache[basename] = newPath;
            return newPath;
          }

          final categoryIdMap = <int, int>{};
          final productIdMap = <int, int>{};
          var addedCategories = 0;
          var addedProducts = 0;
          var addedQuotations = 0;

          await _db.transaction(() async {
            final backupCategories =
                await otherDb.select(otherDb.categories).get();
            for (final c in backupCategories) {
              final existing = await (_db.select(_db.categories)
                    ..where((t) => t.name.equals(c.name)))
                  .getSingleOrNull();
              if (existing != null) {
                categoryIdMap[c.id] = existing.id;
              } else {
                final inserted = await _db.into(_db.categories).insertReturning(
                    CategoriesCompanion.insert(
                        name: c.name,
                        description: Value(c.description)));
                categoryIdMap[c.id] = inserted.id;
                addedCategories++;
              }
            }

            final backupProducts =
                await otherDb.select(otherDb.products).get();
            for (final prod in backupProducts) {
              final existing = await (_db.select(_db.products)
                    ..where((t) => t.productCode.equals(prod.productCode)))
                  .getSingleOrNull();
              if (existing != null) {
                productIdMap[prod.id] = existing.id;
                continue;
              }
              final newCategoryId = categoryIdMap[prod.categoryId];
              if (newCategoryId == null) continue;
              final inserted = await _db.into(_db.products).insertReturning(
                  ProductsCompanion.insert(
                    productCode: prod.productCode,
                    name: prod.name,
                    categoryId: newCategoryId,
                    description: Value(prod.description),
                    brand: Value(prod.brand),
                    material: Value(prod.material),
                    color: Value(prod.color),
                    dimensions: Value(prod.dimensions),
                    unit: Value(prod.unit),
                    warranty: Value(prod.warranty),
                    videoLink: Value(prod.videoLink),
                    costPrice: Value(prod.costPrice),
                    sellingPrice: Value(prod.sellingPrice),
                    taxRate: Value(prod.taxRate),
                    stock: Value(prod.stock),
                    isActive: Value(prod.isActive),
                  ));
              productIdMap[prod.id] = inserted.id;
              addedProducts++;

              final images = await (otherDb.select(otherDb.productImages)
                    ..where((t) => t.productId.equals(prod.id)))
                  .get();
              for (final img in images) {
                final newPath = await copyImage(img.path);
                if (newPath.isEmpty) continue;
                await _db.into(_db.productImages).insert(
                    ProductImagesCompanion.insert(
                        productId: inserted.id,
                        path: newPath,
                        sortOrder: Value(img.sortOrder)));
              }
            }

            final backupQuotations =
                await otherDb.select(otherDb.quotations).get();
            for (final q in backupQuotations) {
              var number = q.quotationNumber;
              var attempt = 1;
              while (await (_db.select(_db.quotations)
                        ..where((t) => t.quotationNumber.equals(number)))
                      .getSingleOrNull() !=
                  null) {
                attempt++;
                number = '${q.quotationNumber}-$attempt';
              }
              final renamed = number != q.quotationNumber;

              final insertedQ =
                  await _db.into(_db.quotations).insertReturning(
                        QuotationsCompanion.insert(
                          quotationNumber: number,
                          serialNo: Value(renamed
                              ? QuotationRepository.buildSerial(
                                  number, q.customerName)
                              : q.serialNo),
                          customerName: Value(q.customerName),
                          projectName: Value(q.projectName),
                          salesperson: Value(q.salesperson),
                          quotationDate: Value(q.quotationDate),
                          taxPercent: Value(q.taxPercent),
                          deliveryCharges: Value(q.deliveryCharges),
                          notes: Value(q.notes),
                          terms: Value(q.terms),
                        ),
                      );
              addedQuotations++;

              final items = await (otherDb.select(otherDb.quotationItems)
                    ..where((t) => t.quotationId.equals(q.id))
                    ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
                  .get();
              for (final item in items) {
                final newImagePath = await copyImage(item.imagePath);
                await _db.into(_db.quotationItems).insert(
                      QuotationItemsCompanion.insert(
                        quotationId: insertedQ.id,
                        productId: Value(item.productId == null
                            ? null
                            : productIdMap[item.productId]),
                        itemCode: item.itemCode,
                        itemName: Value(item.itemName),
                        category: Value(item.category),
                        description: Value(item.description),
                        imagePath: Value(newImagePath),
                        quantity: Value(item.quantity),
                        unitPrice: Value(item.unitPrice),
                        taxRate: Value(item.taxRate),
                        sortOrder: Value(item.sortOrder),
                        isOptional: Value(item.isOptional),
                      ),
                    );
              }
            }
          });

          return MergeSummary(
            categories: addedCategories,
            products: addedProducts,
            quotations: addedQuotations,
          );
        } finally {
          await otherDb.close();
          final tempFile = File(tempDbPath);
          if (await tempFile.exists()) await tempFile.delete();
        }
      });
}
