import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';
import 'image_service.dart';

/// Local backup & restore.
///
/// A backup is a folder containing the SQLite database file plus the entire
/// images directory, stamped with the backup time.
class BackupService {
  BackupService(this._db, this._images);

  final AppDatabase _db;
  final ImageService _images;

  Future<File> _databaseFile() async {
    final docs = await getApplicationDocumentsDirectory();
    return File(p.join(docs.path, 'quotation_generator.sqlite'));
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
        final backupDb = File(p.join(backupDirPath, 'quotation_generator.sqlite'));
        if (!await backupDb.exists()) {
          throw Exception(
              'Selected folder is not a valid Quotation Generator backup '
              '(quotation_generator.sqlite not found)');
        }

        // Close current connections and swap the file.
        await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
        await _db.close();

        final dbFile = await _databaseFile();
        await backupDb.copy(dbFile.path);

        // Remove stale WAL/SHM from the previous database.
        for (final suffix in ['-wal', '-shm']) {
          final f = File('${dbFile.path}$suffix');
          if (await f.exists()) await f.delete();
        }

        final backupImages = Directory(p.join(backupDirPath, 'images'));
        if (await backupImages.exists()) {
          final imagesDir = await _images.imagesDirectory();
          await for (final entity in backupImages.list()) {
            if (entity is File) {
              await entity
                  .copy(p.join(imagesDir.path, p.basename(entity.path)));
            }
          }
        }
      });

  /// Copies just the raw database file to [targetPath] (Export Database).
  Future<Result<String>> exportDatabase(String targetPath) => guard(() async {
        await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
        final dbFile = await _databaseFile();
        final out = targetPath.toLowerCase().endsWith('.sqlite')
            ? targetPath
            : '$targetPath.sqlite';
        await dbFile.copy(out);
        return out;
      });

  /// Replaces the database with [sourcePath] (Import Database).
  /// The app must be restarted afterwards.
  Future<Result<void>> importDatabase(String sourcePath) => guard(() async {
        final source = File(sourcePath);
        if (!await source.exists()) throw Exception('File not found');
        await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
        await _db.close();
        final dbFile = await _databaseFile();
        await source.copy(dbFile.path);
        for (final suffix in ['-wal', '-shm']) {
          final f = File('${dbFile.path}$suffix');
          if (await f.exists()) await f.delete();
        }
      });
}
