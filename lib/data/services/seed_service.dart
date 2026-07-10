import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../database/app_database.dart';
import '../repositories/settings_repository.dart';
import 'image_service.dart';

/// Imports the bundled chair catalog (extracted from the company's Excel
/// sheet) on first launch: categories, products, images, company profile,
/// and default settings.
class SeedService {
  SeedService(this._db, this._images, this._settings);

  final AppDatabase _db;
  final ImageService _images;
  final SettingsRepository _settings;

  Future<void> seedIfNeeded() async {
    final seeded = await _settings.get(SettingKeys.seeded);
    if (seeded == 'true') return;

    await _seedSettings();
    await _seedCompanyInfo();
    await _seedCatalog();

    await _settings.set(SettingKeys.seeded, 'true');
  }

  Future<void> _seedSettings() async {
    await _settings.set(SettingKeys.currency, AppDefaults.currency);
    await _settings.set(SettingKeys.taxPercent, AppDefaults.taxPercent);
    await _settings.set(
        SettingKeys.quotationPrefix, AppDefaults.quotationPrefix);
    await _settings.set(SettingKeys.defaultTerms, AppDefaults.defaultTerms);
  }

  Future<void> _seedCompanyInfo() async {
    // If a prior run already imported the logo (e.g. this step succeeded
    // but a later seeding step threw, so seedIfNeeded retries on next
    // launch), reuse it instead of importing a fresh copy each retry and
    // orphaning the previous file.
    var logoPath = (await _settings.getCompanyInfo()).logoPath;
    if (logoPath.isEmpty) {
      try {
        final bytes =
            await rootBundle.load('assets/seed/images/company_logo.png');
        logoPath =
            await _images.importBytes(bytes.buffer.asUint8List(), '.png');
      } catch (_) {
        // Logo asset missing — company can set one in Settings.
      }
    }

    await _settings.saveCompanyInfo(CompanyInfosCompanion(
      name: const Value('Workplace Inspirations'),
      logoPath: Value(logoPath),
      website: const Value('www.workplaceinspirations.com'),
      email: const Value('info@workplaceinspirations.com'),
      headOfficeLabel: const Value('Karachi Head Office'),
      headOfficeAddress: const Value(
          'Suite 301, Plot 4-C, Main Khayaban e Ittehad,\nPhase 7, DHA, Karachi'),
      headOfficeTel: const Value('Tel: +92 21 35893946, +92 21 35893947'),
      branchOfficeLabel: const Value('Lahore Office'),
      branchOfficeAddress:
          const Value('2nd Floor, Building # 57, CCA,\nPhase 6, DHA, Lahore'),
      branchOfficeTel: const Value('Tel: +92 42 32173391, +92 42 32172171'),
      ntn: const Value('5060989-1'),
      strn: const Value('3277876157255'),
    ));
  }

  Future<void> _seedCatalog() async {
    final raw = await rootBundle.loadString('assets/seed/products.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();

    final categoryIds = <String, int>{};

    await _db.transaction(() async {
      for (final item in list) {
        final categoryName = (item['category'] as String?)?.trim() ?? 'Chairs';
        var categoryId = categoryIds[categoryName];
        if (categoryId == null) {
          final existing = await (_db.select(_db.categories)
                ..where((c) => c.name.equals(categoryName)))
              .getSingleOrNull();
          categoryId = existing?.id ??
              (await _db.into(_db.categories).insertReturning(
                      CategoriesCompanion.insert(name: categoryName)))
                  .id;
          categoryIds[categoryName] = categoryId;
        }

        final code = (item['productCode'] as String).trim();
        final exists = await (_db.select(_db.products)
              ..where((p) => p.productCode.equals(code)))
            .getSingleOrNull();
        if (exists != null) continue;

        final product =
            await _db.into(_db.products).insertReturning(ProductsCompanion(
                  productCode: Value(code),
                  name: Value((item['name'] as String).trim()),
                  categoryId: Value(categoryId),
                  description: Value(item['description'] as String? ?? ''),
                  dimensions: Value(item['size'] as String? ?? ''),
                  warranty:
                      Value(item['warranty'] as String? ?? 'Warranty 5 Years'),
                  sellingPrice:
                      Value((item['sellingPrice'] as num?)?.toDouble() ?? 0),
                ));

        final imageName = item['image'] as String?;
        if (imageName != null) {
          try {
            final bytes =
                await rootBundle.load('assets/seed/images/$imageName');
            final ext = imageName.contains('.')
                ? imageName.substring(imageName.lastIndexOf('.'))
                : '.png';
            final stored =
                await _images.importBytes(bytes.buffer.asUint8List(), ext);
            await _db
                .into(_db.productImages)
                .insert(ProductImagesCompanion.insert(
                  productId: product.id,
                  path: stored,
                  offsetX: Value((item['imageOffsetX'] as num?)?.toDouble()),
                  offsetY: Value((item['imageOffsetY'] as num?)?.toDouble()),
                  scaleX: Value((item['imageScaleX'] as num?)?.toDouble()),
                  scaleY: Value((item['imageScaleY'] as num?)?.toDouble()),
                ));
          } catch (_) {
            // Missing asset image — product simply has no photo.
          }
        }
      }
    });
  }
}
