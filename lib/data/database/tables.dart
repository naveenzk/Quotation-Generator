import 'package:drift/drift.dart';

/// Product / furniture categories.
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100).unique()();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Furniture catalog items.
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get productCode => text().withLength(min: 1, max: 100).unique()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get brand => text().withDefault(const Constant(''))();
  TextColumn get material => text().withDefault(const Constant(''))();
  TextColumn get color => text().withDefault(const Constant(''))();
  TextColumn get dimensions => text().withDefault(const Constant(''))();
  TextColumn get unit => text().withDefault(const Constant('pcs'))();
  TextColumn get warranty => text().withDefault(const Constant(''))();
  TextColumn get videoLink => text().withDefault(const Constant(''))();
  RealColumn get costPrice => real().withDefault(const Constant(0))();
  RealColumn get sellingPrice => real().withDefault(const Constant(0))();
  RealColumn get taxRate => real().withDefault(const Constant(0))();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get modifiedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Multiple images per product (paths inside app documents/images).
class ProductImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get path => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// PDF photo-box framing (pan/zoom/stretch). Null = default framing
  /// (contain-fit, centered) — the app's original look.
  RealColumn get offsetX => real().nullable()();
  RealColumn get offsetY => real().nullable()();
  RealColumn get scaleX => real().nullable()();
  RealColumn get scaleY => real().nullable()();
}

/// Quotation header.
class Quotations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get quotationNumber =>
      text().withLength(min: 1, max: 50).unique()();
  TextColumn get serialNo => text().withDefault(const Constant(''))();
  TextColumn get customerName => text().withDefault(const Constant(''))();
  TextColumn get projectName => text().withDefault(const Constant(''))();
  TextColumn get salesperson => text().withDefault(const Constant(''))();
  DateTimeColumn get quotationDate =>
      dateTime().withDefault(currentDateAndTime)();
  RealColumn get taxPercent => real().withDefault(const Constant(0))();
  RealColumn get deliveryCharges => real().withDefault(const Constant(0))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get terms => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get modifiedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Quotation line items. Product data is snapshotted so old quotations
/// stay correct when the catalog changes later.
class QuotationItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get quotationId =>
      integer().references(Quotations, #id, onDelete: KeyAction.cascade)();
  IntColumn get productId => integer()
      .nullable()
      .references(Products, #id, onDelete: KeyAction.setNull)();
  TextColumn get itemCode => text()();
  TextColumn get itemName => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get imagePath => text().withDefault(const Constant(''))();
  RealColumn get quantity => real().withDefault(const Constant(1))();
  RealColumn get unitPrice => real().withDefault(const Constant(0))();
  RealColumn get taxRate => real().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Optional items are shown on the quotation (with a red OPTION marker)
  /// but excluded from quantities and totals.
  BoolColumn get isOptional => boolean().withDefault(const Constant(false))();

  /// PDF photo-box framing, snapshotted from the product image at the time
  /// this item was added — see the class comment above for why product
  /// data is copied rather than referenced.
  RealColumn get imageOffsetX => real().nullable()();
  RealColumn get imageOffsetY => real().nullable()();
  RealColumn get imageScaleX => real().nullable()();
  RealColumn get imageScaleY => real().nullable()();
}

/// Simple key/value application settings.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Company profile used on quotations and PDF output (single row, id = 1).
class CompanyInfos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withDefault(const Constant('Workplace Inspirations'))();
  TextColumn get logoPath => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get website => text().withDefault(const Constant(''))();
  TextColumn get headOfficeLabel =>
      text().withDefault(const Constant('Karachi Head Office'))();
  TextColumn get headOfficeAddress => text().withDefault(const Constant(''))();
  TextColumn get headOfficeTel => text().withDefault(const Constant(''))();
  TextColumn get branchOfficeLabel =>
      text().withDefault(const Constant('Lahore Office'))();
  TextColumn get branchOfficeAddress =>
      text().withDefault(const Constant(''))();
  TextColumn get branchOfficeTel => text().withDefault(const Constant(''))();
  TextColumn get ntn => text().withDefault(const Constant(''))();
  TextColumn get strn => text().withDefault(const Constant(''))();
}
