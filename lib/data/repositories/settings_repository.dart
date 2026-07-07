import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Well-known setting keys.
abstract final class SettingKeys {
  static const currency = 'currency';
  static const taxPercent = 'tax_percent';
  static const quotationPrefix = 'quotation_prefix';
  static const defaultTerms = 'default_terms';
  static const backupLocation = 'backup_location';
  static const seeded = 'seeded';
  static const defaultSalesperson = 'default_salesperson';
  static const deliveryCharges = 'default_delivery_charges';
  static const themeMode = 'theme_mode';
}

abstract final class AppDefaults {
  static const currency = 'Rs';
  static const taxPercent = '25';
  static const quotationPrefix = 'KARWI';
  static const defaultTerms = '''
Payment Terms: 100% Advance with the order.
All prices quoted are ex-Karachi.
All prices quoted are approximate prices and are subject to variation/ currency exchange rates at the time of final quote.
The prices included in this refer specifically to the above mentioned items and quantities.
If there is any change to such, we reserve to right to revise prices.
Delivery within 5-6 Working Days.
Images are for model reference use only and are subject to final specification and details.''';
}

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  Future<String> get(String key, {String fallback = ''}) async {
    final row = await (_db.select(_db.settings)
          ..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return row?.value ?? fallback;
  }

  Stream<Map<String, String>> watchAll() =>
      _db.select(_db.settings).watch().map(
          (rows) => {for (final r in rows) r.key: r.value});

  Future<void> set(String key, String value) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
  }

  Future<Map<String, String>> getAll() async {
    final rows = await _db.select(_db.settings).get();
    return {for (final r in rows) r.key: r.value};
  }

  // ----- Company info (single row, id 1) -----

  Future<CompanyInfo> getCompanyInfo() async {
    final existing = await (_db.select(_db.companyInfos)
          ..orderBy([(c) => OrderingTerm.asc(c.id)])
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return existing;
    return _db
        .into(_db.companyInfos)
        .insertReturning(const CompanyInfosCompanion());
  }

  Stream<CompanyInfo?> watchCompanyInfo() => (_db.select(_db.companyInfos)
        ..orderBy([(c) => OrderingTerm.asc(c.id)])
        ..limit(1))
      .watchSingleOrNull();

  Future<void> saveCompanyInfo(CompanyInfosCompanion data) async {
    final current = await getCompanyInfo();
    await (_db.update(_db.companyInfos)
          ..where((c) => c.id.equals(current.id)))
        .write(data);
  }
}
