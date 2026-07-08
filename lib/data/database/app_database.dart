import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Categories,
  Products,
  ProductImages,
  Quotations,
  QuotationItems,
  Settings,
  CompanyInfos,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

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
          if (from < 3) {
            // Drop the old customer_id index first — alterTable() below
            // would otherwise try to recreate it against the new table,
            // which no longer has that column.
            await customStatement('DROP INDEX IF EXISTS idx_quotations_customer');
            // Replace the customers table + FK with a plain text name on
            // the quotation itself — customers are no longer a managed
            // entity, just typed in per quotation.
            await m.alterTable(TableMigration(
              quotations,
              newColumns: [quotations.customerName],
              columnTransformer: {
                quotations.customerName: const CustomExpression<String>(
                  "COALESCE((SELECT customer_name FROM customers "
                  "WHERE customers.id = quotations.customer_id), '')",
                ),
              },
            ));
            await m.deleteTable('customers');
          }
          if (from < 4) {
            await m.addColumn(products, products.videoLink);
          }
          if (from < 5) {
            await m.alterTable(TableMigration(quotations));
          }
          if (from < 6) {
            await m.alterTable(TableMigration(products));
            await m.alterTable(TableMigration(quotationItems));
          }
          if (from < 7) {
            await m.addColumn(productImages, productImages.offsetX);
            await m.addColumn(productImages, productImages.offsetY);
            await m.addColumn(productImages, productImages.scaleX);
            await m.addColumn(productImages, productImages.scaleY);
            await m.addColumn(quotationItems, quotationItems.imageOffsetX);
            await m.addColumn(quotationItems, quotationItems.imageOffsetY);
            await m.addColumn(quotationItems, quotationItems.imageScaleX);
            await m.addColumn(quotationItems, quotationItems.imageScaleY);
          }
          // alterTable(TableMigration(...)) above drops and recreates
          // tables, which drops SQLite indexes along with them. Recreate
          // them unconditionally (CREATE INDEX IF NOT EXISTS is idempotent)
          // so upgrading installs don't silently lose query indexes.
          await _createIndexes();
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
        'CREATE INDEX IF NOT EXISTS idx_quotations_date ON quotations(quotation_date)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_quotation_items_quotation ON quotation_items(quotation_id)');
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
