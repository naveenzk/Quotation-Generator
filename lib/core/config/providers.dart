import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/quotation_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/backup_service.dart';
import '../../data/services/excel_export_service.dart';
import '../../data/services/image_service.dart';
import '../../data/services/pdf_service.dart';
import '../../data/services/seed_service.dart';

/// Single database instance for the app lifetime.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final imageServiceProvider = Provider<ImageService>((ref) => ImageService());

final categoryRepositoryProvider = Provider<CategoryRepository>(
    (ref) => CategoryRepository(ref.watch(databaseProvider)));

final productRepositoryProvider = Provider<ProductRepository>((ref) =>
    ProductRepository(
        ref.watch(databaseProvider), ref.watch(imageServiceProvider)));

final quotationRepositoryProvider = Provider<QuotationRepository>(
    (ref) => QuotationRepository(ref.watch(databaseProvider)));

final settingsRepositoryProvider = Provider<SettingsRepository>(
    (ref) => SettingsRepository(ref.watch(databaseProvider)));

final seedServiceProvider = Provider<SeedService>((ref) => SeedService(
      ref.watch(databaseProvider),
      ref.watch(imageServiceProvider),
      ref.watch(settingsRepositoryProvider),
    ));

final backupServiceProvider = Provider<BackupService>((ref) => BackupService(
      ref.watch(databaseProvider),
      ref.watch(imageServiceProvider),
    ));

final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());

final excelExportServiceProvider =
    Provider<ExcelExportService>((ref) => ExcelExportService());

/// Completes once first-run seeding has finished.
final appBootstrapProvider = FutureProvider<void>((ref) async {
  await ref.watch(seedServiceProvider).seedIfNeeded();
});

/// Reactive app settings map.
final settingsProvider = StreamProvider<Map<String, String>>(
    (ref) => ref.watch(settingsRepositoryProvider).watchAll());

/// Currency symbol shortcut.
final currencyProvider = Provider<String>((ref) {
  final settings = ref.watch(settingsProvider).value;
  return settings?[SettingKeys.currency] ?? AppDefaults.currency;
});

/// Reactive company info.
final companyInfoProvider = StreamProvider<CompanyInfo?>(
    (ref) => ref.watch(settingsRepositoryProvider).watchCompanyInfo());

/// Light/dark mode, persisted in the settings key-value store.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsProvider).value;
  return settings?[SettingKeys.themeMode] == 'dark'
      ? ThemeMode.dark
      : ThemeMode.light;
});

