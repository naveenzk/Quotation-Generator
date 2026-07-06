import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

export 'tables.dart' show QuotationStatus;

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Categories,
  Products,
  ProductImages,
  Customers,
  Quotations,
  QuotationItems,
  Settings,
  CompanyInfos,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(quotationItems, quotationItems.isOptional);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_products_name ON products(name)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_product_images_product ON product_images(product_id)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_quotations_customer ON quotations(customer_id)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_quotations_date ON quotations(quotation_date)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_quotation_items_quotation ON quotation_items(quotation_id)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_customers_name ON customers(customer_name)');
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'quotation_generator',
      native: DriftNativeOptions(
        databaseDirectory: getApplicationDocumentsDirectory,
      ),
    );
  }
}
