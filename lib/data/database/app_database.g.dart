// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, description, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;
  final String description;
  final DateTime createdAt;
  const Category({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      createdAt: Value(createdAt),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Category copyWith({
    int? id,
    String? name,
    String? description,
    DateTime? createdAt,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.createdAt == this.createdAt);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<DateTime> createdAt;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<DateTime>? createdAt,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productCodeMeta = const VerificationMeta(
    'productCode',
  );
  @override
  late final GeneratedColumn<String> productCode = GeneratedColumn<String>(
    'product_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _materialMeta = const VerificationMeta(
    'material',
  );
  @override
  late final GeneratedColumn<String> material = GeneratedColumn<String>(
    'material',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dimensionsMeta = const VerificationMeta(
    'dimensions',
  );
  @override
  late final GeneratedColumn<String> dimensions = GeneratedColumn<String>(
    'dimensions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pcs'),
  );
  static const VerificationMeta _warrantyMeta = const VerificationMeta(
    'warranty',
  );
  @override
  late final GeneratedColumn<String> warranty = GeneratedColumn<String>(
    'warranty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _videoLinkMeta = const VerificationMeta(
    'videoLink',
  );
  @override
  late final GeneratedColumn<String> videoLink = GeneratedColumn<String>(
    'video_link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<double> costPrice = GeneratedColumn<double>(
    'cost_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sellingPriceMeta = const VerificationMeta(
    'sellingPrice',
  );
  @override
  late final GeneratedColumn<double> sellingPrice = GeneratedColumn<double>(
    'selling_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _taxRateMeta = const VerificationMeta(
    'taxRate',
  );
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
    'tax_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  @override
  late final GeneratedColumn<int> stock = GeneratedColumn<int>(
    'stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productCode,
    name,
    categoryId,
    description,
    brand,
    material,
    color,
    dimensions,
    unit,
    warranty,
    videoLink,
    costPrice,
    sellingPrice,
    taxRate,
    stock,
    isActive,
    createdAt,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_code')) {
      context.handle(
        _productCodeMeta,
        productCode.isAcceptableOrUnknown(
          data['product_code']!,
          _productCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('material')) {
      context.handle(
        _materialMeta,
        material.isAcceptableOrUnknown(data['material']!, _materialMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('dimensions')) {
      context.handle(
        _dimensionsMeta,
        dimensions.isAcceptableOrUnknown(data['dimensions']!, _dimensionsMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('warranty')) {
      context.handle(
        _warrantyMeta,
        warranty.isAcceptableOrUnknown(data['warranty']!, _warrantyMeta),
      );
    }
    if (data.containsKey('video_link')) {
      context.handle(
        _videoLinkMeta,
        videoLink.isAcceptableOrUnknown(data['video_link']!, _videoLinkMeta),
      );
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    }
    if (data.containsKey('selling_price')) {
      context.handle(
        _sellingPriceMeta,
        sellingPrice.isAcceptableOrUnknown(
          data['selling_price']!,
          _sellingPriceMeta,
        ),
      );
    }
    if (data.containsKey('tax_rate')) {
      context.handle(
        _taxRateMeta,
        taxRate.isAcceptableOrUnknown(data['tax_rate']!, _taxRateMeta),
      );
    }
    if (data.containsKey('stock')) {
      context.handle(
        _stockMeta,
        stock.isAcceptableOrUnknown(data['stock']!, _stockMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      material: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      dimensions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimensions'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      warranty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warranty'],
      )!,
      videoLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_link'],
      )!,
      costPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost_price'],
      )!,
      sellingPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}selling_price'],
      )!,
      taxRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tax_rate'],
      )!,
      stock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final int id;
  final String productCode;
  final String name;
  final int categoryId;
  final String description;
  final String brand;
  final String material;
  final String color;
  final String dimensions;
  final String unit;
  final String warranty;
  final String videoLink;
  final double costPrice;
  final double sellingPrice;
  final double taxRate;
  final int stock;
  final bool isActive;
  final DateTime createdAt;
  final DateTime modifiedAt;
  const Product({
    required this.id,
    required this.productCode,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.brand,
    required this.material,
    required this.color,
    required this.dimensions,
    required this.unit,
    required this.warranty,
    required this.videoLink,
    required this.costPrice,
    required this.sellingPrice,
    required this.taxRate,
    required this.stock,
    required this.isActive,
    required this.createdAt,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_code'] = Variable<String>(productCode);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<int>(categoryId);
    map['description'] = Variable<String>(description);
    map['brand'] = Variable<String>(brand);
    map['material'] = Variable<String>(material);
    map['color'] = Variable<String>(color);
    map['dimensions'] = Variable<String>(dimensions);
    map['unit'] = Variable<String>(unit);
    map['warranty'] = Variable<String>(warranty);
    map['video_link'] = Variable<String>(videoLink);
    map['cost_price'] = Variable<double>(costPrice);
    map['selling_price'] = Variable<double>(sellingPrice);
    map['tax_rate'] = Variable<double>(taxRate);
    map['stock'] = Variable<int>(stock);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      productCode: Value(productCode),
      name: Value(name),
      categoryId: Value(categoryId),
      description: Value(description),
      brand: Value(brand),
      material: Value(material),
      color: Value(color),
      dimensions: Value(dimensions),
      unit: Value(unit),
      warranty: Value(warranty),
      videoLink: Value(videoLink),
      costPrice: Value(costPrice),
      sellingPrice: Value(sellingPrice),
      taxRate: Value(taxRate),
      stock: Value(stock),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<int>(json['id']),
      productCode: serializer.fromJson<String>(json['productCode']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      description: serializer.fromJson<String>(json['description']),
      brand: serializer.fromJson<String>(json['brand']),
      material: serializer.fromJson<String>(json['material']),
      color: serializer.fromJson<String>(json['color']),
      dimensions: serializer.fromJson<String>(json['dimensions']),
      unit: serializer.fromJson<String>(json['unit']),
      warranty: serializer.fromJson<String>(json['warranty']),
      videoLink: serializer.fromJson<String>(json['videoLink']),
      costPrice: serializer.fromJson<double>(json['costPrice']),
      sellingPrice: serializer.fromJson<double>(json['sellingPrice']),
      taxRate: serializer.fromJson<double>(json['taxRate']),
      stock: serializer.fromJson<int>(json['stock']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productCode': serializer.toJson<String>(productCode),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<int>(categoryId),
      'description': serializer.toJson<String>(description),
      'brand': serializer.toJson<String>(brand),
      'material': serializer.toJson<String>(material),
      'color': serializer.toJson<String>(color),
      'dimensions': serializer.toJson<String>(dimensions),
      'unit': serializer.toJson<String>(unit),
      'warranty': serializer.toJson<String>(warranty),
      'videoLink': serializer.toJson<String>(videoLink),
      'costPrice': serializer.toJson<double>(costPrice),
      'sellingPrice': serializer.toJson<double>(sellingPrice),
      'taxRate': serializer.toJson<double>(taxRate),
      'stock': serializer.toJson<int>(stock),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
    };
  }

  Product copyWith({
    int? id,
    String? productCode,
    String? name,
    int? categoryId,
    String? description,
    String? brand,
    String? material,
    String? color,
    String? dimensions,
    String? unit,
    String? warranty,
    String? videoLink,
    double? costPrice,
    double? sellingPrice,
    double? taxRate,
    int? stock,
    bool? isActive,
    DateTime? createdAt,
    DateTime? modifiedAt,
  }) => Product(
    id: id ?? this.id,
    productCode: productCode ?? this.productCode,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    description: description ?? this.description,
    brand: brand ?? this.brand,
    material: material ?? this.material,
    color: color ?? this.color,
    dimensions: dimensions ?? this.dimensions,
    unit: unit ?? this.unit,
    warranty: warranty ?? this.warranty,
    videoLink: videoLink ?? this.videoLink,
    costPrice: costPrice ?? this.costPrice,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    taxRate: taxRate ?? this.taxRate,
    stock: stock ?? this.stock,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      productCode: data.productCode.present
          ? data.productCode.value
          : this.productCode,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      description: data.description.present
          ? data.description.value
          : this.description,
      brand: data.brand.present ? data.brand.value : this.brand,
      material: data.material.present ? data.material.value : this.material,
      color: data.color.present ? data.color.value : this.color,
      dimensions: data.dimensions.present
          ? data.dimensions.value
          : this.dimensions,
      unit: data.unit.present ? data.unit.value : this.unit,
      warranty: data.warranty.present ? data.warranty.value : this.warranty,
      videoLink: data.videoLink.present ? data.videoLink.value : this.videoLink,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      sellingPrice: data.sellingPrice.present
          ? data.sellingPrice.value
          : this.sellingPrice,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      stock: data.stock.present ? data.stock.value : this.stock,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('productCode: $productCode, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('description: $description, ')
          ..write('brand: $brand, ')
          ..write('material: $material, ')
          ..write('color: $color, ')
          ..write('dimensions: $dimensions, ')
          ..write('unit: $unit, ')
          ..write('warranty: $warranty, ')
          ..write('videoLink: $videoLink, ')
          ..write('costPrice: $costPrice, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('taxRate: $taxRate, ')
          ..write('stock: $stock, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productCode,
    name,
    categoryId,
    description,
    brand,
    material,
    color,
    dimensions,
    unit,
    warranty,
    videoLink,
    costPrice,
    sellingPrice,
    taxRate,
    stock,
    isActive,
    createdAt,
    modifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.productCode == this.productCode &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.description == this.description &&
          other.brand == this.brand &&
          other.material == this.material &&
          other.color == this.color &&
          other.dimensions == this.dimensions &&
          other.unit == this.unit &&
          other.warranty == this.warranty &&
          other.videoLink == this.videoLink &&
          other.costPrice == this.costPrice &&
          other.sellingPrice == this.sellingPrice &&
          other.taxRate == this.taxRate &&
          other.stock == this.stock &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<int> id;
  final Value<String> productCode;
  final Value<String> name;
  final Value<int> categoryId;
  final Value<String> description;
  final Value<String> brand;
  final Value<String> material;
  final Value<String> color;
  final Value<String> dimensions;
  final Value<String> unit;
  final Value<String> warranty;
  final Value<String> videoLink;
  final Value<double> costPrice;
  final Value<double> sellingPrice;
  final Value<double> taxRate;
  final Value<int> stock;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.productCode = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.description = const Value.absent(),
    this.brand = const Value.absent(),
    this.material = const Value.absent(),
    this.color = const Value.absent(),
    this.dimensions = const Value.absent(),
    this.unit = const Value.absent(),
    this.warranty = const Value.absent(),
    this.videoLink = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.stock = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    required String productCode,
    required String name,
    required int categoryId,
    this.description = const Value.absent(),
    this.brand = const Value.absent(),
    this.material = const Value.absent(),
    this.color = const Value.absent(),
    this.dimensions = const Value.absent(),
    this.unit = const Value.absent(),
    this.warranty = const Value.absent(),
    this.videoLink = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.stock = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  }) : productCode = Value(productCode),
       name = Value(name),
       categoryId = Value(categoryId);
  static Insertable<Product> custom({
    Expression<int>? id,
    Expression<String>? productCode,
    Expression<String>? name,
    Expression<int>? categoryId,
    Expression<String>? description,
    Expression<String>? brand,
    Expression<String>? material,
    Expression<String>? color,
    Expression<String>? dimensions,
    Expression<String>? unit,
    Expression<String>? warranty,
    Expression<String>? videoLink,
    Expression<double>? costPrice,
    Expression<double>? sellingPrice,
    Expression<double>? taxRate,
    Expression<int>? stock,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productCode != null) 'product_code': productCode,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (description != null) 'description': description,
      if (brand != null) 'brand': brand,
      if (material != null) 'material': material,
      if (color != null) 'color': color,
      if (dimensions != null) 'dimensions': dimensions,
      if (unit != null) 'unit': unit,
      if (warranty != null) 'warranty': warranty,
      if (videoLink != null) 'video_link': videoLink,
      if (costPrice != null) 'cost_price': costPrice,
      if (sellingPrice != null) 'selling_price': sellingPrice,
      if (taxRate != null) 'tax_rate': taxRate,
      if (stock != null) 'stock': stock,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
    });
  }

  ProductsCompanion copyWith({
    Value<int>? id,
    Value<String>? productCode,
    Value<String>? name,
    Value<int>? categoryId,
    Value<String>? description,
    Value<String>? brand,
    Value<String>? material,
    Value<String>? color,
    Value<String>? dimensions,
    Value<String>? unit,
    Value<String>? warranty,
    Value<String>? videoLink,
    Value<double>? costPrice,
    Value<double>? sellingPrice,
    Value<double>? taxRate,
    Value<int>? stock,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      productCode: productCode ?? this.productCode,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      material: material ?? this.material,
      color: color ?? this.color,
      dimensions: dimensions ?? this.dimensions,
      unit: unit ?? this.unit,
      warranty: warranty ?? this.warranty,
      videoLink: videoLink ?? this.videoLink,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      taxRate: taxRate ?? this.taxRate,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productCode.present) {
      map['product_code'] = Variable<String>(productCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (material.present) {
      map['material'] = Variable<String>(material.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (dimensions.present) {
      map['dimensions'] = Variable<String>(dimensions.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (warranty.present) {
      map['warranty'] = Variable<String>(warranty.value);
    }
    if (videoLink.present) {
      map['video_link'] = Variable<String>(videoLink.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<double>(costPrice.value);
    }
    if (sellingPrice.present) {
      map['selling_price'] = Variable<double>(sellingPrice.value);
    }
    if (taxRate.present) {
      map['tax_rate'] = Variable<double>(taxRate.value);
    }
    if (stock.present) {
      map['stock'] = Variable<int>(stock.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('productCode: $productCode, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('description: $description, ')
          ..write('brand: $brand, ')
          ..write('material: $material, ')
          ..write('color: $color, ')
          ..write('dimensions: $dimensions, ')
          ..write('unit: $unit, ')
          ..write('warranty: $warranty, ')
          ..write('videoLink: $videoLink, ')
          ..write('costPrice: $costPrice, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('taxRate: $taxRate, ')
          ..write('stock: $stock, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductImagesTable extends ProductImages
    with TableInfo<$ProductImagesTable, ProductImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _offsetXMeta = const VerificationMeta(
    'offsetX',
  );
  @override
  late final GeneratedColumn<double> offsetX = GeneratedColumn<double>(
    'offset_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offsetYMeta = const VerificationMeta(
    'offsetY',
  );
  @override
  late final GeneratedColumn<double> offsetY = GeneratedColumn<double>(
    'offset_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scaleXMeta = const VerificationMeta('scaleX');
  @override
  late final GeneratedColumn<double> scaleX = GeneratedColumn<double>(
    'scale_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scaleYMeta = const VerificationMeta('scaleY');
  @override
  late final GeneratedColumn<double> scaleY = GeneratedColumn<double>(
    'scale_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    path,
    sortOrder,
    offsetX,
    offsetY,
    scaleX,
    scaleY,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('offset_x')) {
      context.handle(
        _offsetXMeta,
        offsetX.isAcceptableOrUnknown(data['offset_x']!, _offsetXMeta),
      );
    }
    if (data.containsKey('offset_y')) {
      context.handle(
        _offsetYMeta,
        offsetY.isAcceptableOrUnknown(data['offset_y']!, _offsetYMeta),
      );
    }
    if (data.containsKey('scale_x')) {
      context.handle(
        _scaleXMeta,
        scaleX.isAcceptableOrUnknown(data['scale_x']!, _scaleXMeta),
      );
    }
    if (data.containsKey('scale_y')) {
      context.handle(
        _scaleYMeta,
        scaleY.isAcceptableOrUnknown(data['scale_y']!, _scaleYMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      offsetX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}offset_x'],
      ),
      offsetY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}offset_y'],
      ),
      scaleX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scale_x'],
      ),
      scaleY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scale_y'],
      ),
    );
  }

  @override
  $ProductImagesTable createAlias(String alias) {
    return $ProductImagesTable(attachedDatabase, alias);
  }
}

class ProductImage extends DataClass implements Insertable<ProductImage> {
  final int id;
  final int productId;
  final String path;
  final int sortOrder;

  /// PDF photo-box framing (pan/zoom/stretch). Null = default framing
  /// (contain-fit, centered) — the app's original look.
  final double? offsetX;
  final double? offsetY;
  final double? scaleX;
  final double? scaleY;
  const ProductImage({
    required this.id,
    required this.productId,
    required this.path,
    required this.sortOrder,
    this.offsetX,
    this.offsetY,
    this.scaleX,
    this.scaleY,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['path'] = Variable<String>(path);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || offsetX != null) {
      map['offset_x'] = Variable<double>(offsetX);
    }
    if (!nullToAbsent || offsetY != null) {
      map['offset_y'] = Variable<double>(offsetY);
    }
    if (!nullToAbsent || scaleX != null) {
      map['scale_x'] = Variable<double>(scaleX);
    }
    if (!nullToAbsent || scaleY != null) {
      map['scale_y'] = Variable<double>(scaleY);
    }
    return map;
  }

  ProductImagesCompanion toCompanion(bool nullToAbsent) {
    return ProductImagesCompanion(
      id: Value(id),
      productId: Value(productId),
      path: Value(path),
      sortOrder: Value(sortOrder),
      offsetX: offsetX == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetX),
      offsetY: offsetY == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetY),
      scaleX: scaleX == null && nullToAbsent
          ? const Value.absent()
          : Value(scaleX),
      scaleY: scaleY == null && nullToAbsent
          ? const Value.absent()
          : Value(scaleY),
    );
  }

  factory ProductImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductImage(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['productId']),
      path: serializer.fromJson<String>(json['path']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      offsetX: serializer.fromJson<double?>(json['offsetX']),
      offsetY: serializer.fromJson<double?>(json['offsetY']),
      scaleX: serializer.fromJson<double?>(json['scaleX']),
      scaleY: serializer.fromJson<double?>(json['scaleY']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<int>(productId),
      'path': serializer.toJson<String>(path),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'offsetX': serializer.toJson<double?>(offsetX),
      'offsetY': serializer.toJson<double?>(offsetY),
      'scaleX': serializer.toJson<double?>(scaleX),
      'scaleY': serializer.toJson<double?>(scaleY),
    };
  }

  ProductImage copyWith({
    int? id,
    int? productId,
    String? path,
    int? sortOrder,
    Value<double?> offsetX = const Value.absent(),
    Value<double?> offsetY = const Value.absent(),
    Value<double?> scaleX = const Value.absent(),
    Value<double?> scaleY = const Value.absent(),
  }) => ProductImage(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    path: path ?? this.path,
    sortOrder: sortOrder ?? this.sortOrder,
    offsetX: offsetX.present ? offsetX.value : this.offsetX,
    offsetY: offsetY.present ? offsetY.value : this.offsetY,
    scaleX: scaleX.present ? scaleX.value : this.scaleX,
    scaleY: scaleY.present ? scaleY.value : this.scaleY,
  );
  ProductImage copyWithCompanion(ProductImagesCompanion data) {
    return ProductImage(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      path: data.path.present ? data.path.value : this.path,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      offsetX: data.offsetX.present ? data.offsetX.value : this.offsetX,
      offsetY: data.offsetY.present ? data.offsetY.value : this.offsetY,
      scaleX: data.scaleX.present ? data.scaleX.value : this.scaleX,
      scaleY: data.scaleY.present ? data.scaleY.value : this.scaleY,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductImage(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('path: $path, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('offsetX: $offsetX, ')
          ..write('offsetY: $offsetY, ')
          ..write('scaleX: $scaleX, ')
          ..write('scaleY: $scaleY')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    path,
    sortOrder,
    offsetX,
    offsetY,
    scaleX,
    scaleY,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductImage &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.path == this.path &&
          other.sortOrder == this.sortOrder &&
          other.offsetX == this.offsetX &&
          other.offsetY == this.offsetY &&
          other.scaleX == this.scaleX &&
          other.scaleY == this.scaleY);
}

class ProductImagesCompanion extends UpdateCompanion<ProductImage> {
  final Value<int> id;
  final Value<int> productId;
  final Value<String> path;
  final Value<int> sortOrder;
  final Value<double?> offsetX;
  final Value<double?> offsetY;
  final Value<double?> scaleX;
  final Value<double?> scaleY;
  const ProductImagesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.path = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.offsetX = const Value.absent(),
    this.offsetY = const Value.absent(),
    this.scaleX = const Value.absent(),
    this.scaleY = const Value.absent(),
  });
  ProductImagesCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required String path,
    this.sortOrder = const Value.absent(),
    this.offsetX = const Value.absent(),
    this.offsetY = const Value.absent(),
    this.scaleX = const Value.absent(),
    this.scaleY = const Value.absent(),
  }) : productId = Value(productId),
       path = Value(path);
  static Insertable<ProductImage> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<String>? path,
    Expression<int>? sortOrder,
    Expression<double>? offsetX,
    Expression<double>? offsetY,
    Expression<double>? scaleX,
    Expression<double>? scaleY,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (path != null) 'path': path,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (offsetX != null) 'offset_x': offsetX,
      if (offsetY != null) 'offset_y': offsetY,
      if (scaleX != null) 'scale_x': scaleX,
      if (scaleY != null) 'scale_y': scaleY,
    });
  }

  ProductImagesCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<String>? path,
    Value<int>? sortOrder,
    Value<double?>? offsetX,
    Value<double?>? offsetY,
    Value<double?>? scaleX,
    Value<double?>? scaleY,
  }) {
    return ProductImagesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      path: path ?? this.path,
      sortOrder: sortOrder ?? this.sortOrder,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
      scaleX: scaleX ?? this.scaleX,
      scaleY: scaleY ?? this.scaleY,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (offsetX.present) {
      map['offset_x'] = Variable<double>(offsetX.value);
    }
    if (offsetY.present) {
      map['offset_y'] = Variable<double>(offsetY.value);
    }
    if (scaleX.present) {
      map['scale_x'] = Variable<double>(scaleX.value);
    }
    if (scaleY.present) {
      map['scale_y'] = Variable<double>(scaleY.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductImagesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('path: $path, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('offsetX: $offsetX, ')
          ..write('offsetY: $offsetY, ')
          ..write('scaleX: $scaleX, ')
          ..write('scaleY: $scaleY')
          ..write(')'))
        .toString();
  }
}

class $QuotationsTable extends Quotations
    with TableInfo<$QuotationsTable, Quotation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _quotationNumberMeta = const VerificationMeta(
    'quotationNumber',
  );
  @override
  late final GeneratedColumn<String> quotationNumber = GeneratedColumn<String>(
    'quotation_number',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _serialNoMeta = const VerificationMeta(
    'serialNo',
  );
  @override
  late final GeneratedColumn<String> serialNo = GeneratedColumn<String>(
    'serial_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _projectNameMeta = const VerificationMeta(
    'projectName',
  );
  @override
  late final GeneratedColumn<String> projectName = GeneratedColumn<String>(
    'project_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _salespersonMeta = const VerificationMeta(
    'salesperson',
  );
  @override
  late final GeneratedColumn<String> salesperson = GeneratedColumn<String>(
    'salesperson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quotationDateMeta = const VerificationMeta(
    'quotationDate',
  );
  @override
  late final GeneratedColumn<DateTime> quotationDate =
      GeneratedColumn<DateTime>(
        'quotation_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  static const VerificationMeta _taxPercentMeta = const VerificationMeta(
    'taxPercent',
  );
  @override
  late final GeneratedColumn<double> taxPercent = GeneratedColumn<double>(
    'tax_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deliveryChargesMeta = const VerificationMeta(
    'deliveryCharges',
  );
  @override
  late final GeneratedColumn<double> deliveryCharges = GeneratedColumn<double>(
    'delivery_charges',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _termsMeta = const VerificationMeta('terms');
  @override
  late final GeneratedColumn<String> terms = GeneratedColumn<String>(
    'terms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    quotationNumber,
    serialNo,
    customerName,
    projectName,
    salesperson,
    quotationDate,
    taxPercent,
    deliveryCharges,
    notes,
    terms,
    createdAt,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quotations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Quotation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('quotation_number')) {
      context.handle(
        _quotationNumberMeta,
        quotationNumber.isAcceptableOrUnknown(
          data['quotation_number']!,
          _quotationNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quotationNumberMeta);
    }
    if (data.containsKey('serial_no')) {
      context.handle(
        _serialNoMeta,
        serialNo.isAcceptableOrUnknown(data['serial_no']!, _serialNoMeta),
      );
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('project_name')) {
      context.handle(
        _projectNameMeta,
        projectName.isAcceptableOrUnknown(
          data['project_name']!,
          _projectNameMeta,
        ),
      );
    }
    if (data.containsKey('salesperson')) {
      context.handle(
        _salespersonMeta,
        salesperson.isAcceptableOrUnknown(
          data['salesperson']!,
          _salespersonMeta,
        ),
      );
    }
    if (data.containsKey('quotation_date')) {
      context.handle(
        _quotationDateMeta,
        quotationDate.isAcceptableOrUnknown(
          data['quotation_date']!,
          _quotationDateMeta,
        ),
      );
    }
    if (data.containsKey('tax_percent')) {
      context.handle(
        _taxPercentMeta,
        taxPercent.isAcceptableOrUnknown(data['tax_percent']!, _taxPercentMeta),
      );
    }
    if (data.containsKey('delivery_charges')) {
      context.handle(
        _deliveryChargesMeta,
        deliveryCharges.isAcceptableOrUnknown(
          data['delivery_charges']!,
          _deliveryChargesMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('terms')) {
      context.handle(
        _termsMeta,
        terms.isAcceptableOrUnknown(data['terms']!, _termsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Quotation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Quotation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      quotationNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quotation_number'],
      )!,
      serialNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_no'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      projectName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_name'],
      )!,
      salesperson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}salesperson'],
      )!,
      quotationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}quotation_date'],
      )!,
      taxPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tax_percent'],
      )!,
      deliveryCharges: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delivery_charges'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      terms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}terms'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $QuotationsTable createAlias(String alias) {
    return $QuotationsTable(attachedDatabase, alias);
  }
}

class Quotation extends DataClass implements Insertable<Quotation> {
  final int id;
  final String quotationNumber;
  final String serialNo;
  final String customerName;
  final String projectName;
  final String salesperson;
  final DateTime quotationDate;
  final double taxPercent;
  final double deliveryCharges;
  final String notes;
  final String terms;
  final DateTime createdAt;
  final DateTime modifiedAt;
  const Quotation({
    required this.id,
    required this.quotationNumber,
    required this.serialNo,
    required this.customerName,
    required this.projectName,
    required this.salesperson,
    required this.quotationDate,
    required this.taxPercent,
    required this.deliveryCharges,
    required this.notes,
    required this.terms,
    required this.createdAt,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['quotation_number'] = Variable<String>(quotationNumber);
    map['serial_no'] = Variable<String>(serialNo);
    map['customer_name'] = Variable<String>(customerName);
    map['project_name'] = Variable<String>(projectName);
    map['salesperson'] = Variable<String>(salesperson);
    map['quotation_date'] = Variable<DateTime>(quotationDate);
    map['tax_percent'] = Variable<double>(taxPercent);
    map['delivery_charges'] = Variable<double>(deliveryCharges);
    map['notes'] = Variable<String>(notes);
    map['terms'] = Variable<String>(terms);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    return map;
  }

  QuotationsCompanion toCompanion(bool nullToAbsent) {
    return QuotationsCompanion(
      id: Value(id),
      quotationNumber: Value(quotationNumber),
      serialNo: Value(serialNo),
      customerName: Value(customerName),
      projectName: Value(projectName),
      salesperson: Value(salesperson),
      quotationDate: Value(quotationDate),
      taxPercent: Value(taxPercent),
      deliveryCharges: Value(deliveryCharges),
      notes: Value(notes),
      terms: Value(terms),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory Quotation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Quotation(
      id: serializer.fromJson<int>(json['id']),
      quotationNumber: serializer.fromJson<String>(json['quotationNumber']),
      serialNo: serializer.fromJson<String>(json['serialNo']),
      customerName: serializer.fromJson<String>(json['customerName']),
      projectName: serializer.fromJson<String>(json['projectName']),
      salesperson: serializer.fromJson<String>(json['salesperson']),
      quotationDate: serializer.fromJson<DateTime>(json['quotationDate']),
      taxPercent: serializer.fromJson<double>(json['taxPercent']),
      deliveryCharges: serializer.fromJson<double>(json['deliveryCharges']),
      notes: serializer.fromJson<String>(json['notes']),
      terms: serializer.fromJson<String>(json['terms']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'quotationNumber': serializer.toJson<String>(quotationNumber),
      'serialNo': serializer.toJson<String>(serialNo),
      'customerName': serializer.toJson<String>(customerName),
      'projectName': serializer.toJson<String>(projectName),
      'salesperson': serializer.toJson<String>(salesperson),
      'quotationDate': serializer.toJson<DateTime>(quotationDate),
      'taxPercent': serializer.toJson<double>(taxPercent),
      'deliveryCharges': serializer.toJson<double>(deliveryCharges),
      'notes': serializer.toJson<String>(notes),
      'terms': serializer.toJson<String>(terms),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
    };
  }

  Quotation copyWith({
    int? id,
    String? quotationNumber,
    String? serialNo,
    String? customerName,
    String? projectName,
    String? salesperson,
    DateTime? quotationDate,
    double? taxPercent,
    double? deliveryCharges,
    String? notes,
    String? terms,
    DateTime? createdAt,
    DateTime? modifiedAt,
  }) => Quotation(
    id: id ?? this.id,
    quotationNumber: quotationNumber ?? this.quotationNumber,
    serialNo: serialNo ?? this.serialNo,
    customerName: customerName ?? this.customerName,
    projectName: projectName ?? this.projectName,
    salesperson: salesperson ?? this.salesperson,
    quotationDate: quotationDate ?? this.quotationDate,
    taxPercent: taxPercent ?? this.taxPercent,
    deliveryCharges: deliveryCharges ?? this.deliveryCharges,
    notes: notes ?? this.notes,
    terms: terms ?? this.terms,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  Quotation copyWithCompanion(QuotationsCompanion data) {
    return Quotation(
      id: data.id.present ? data.id.value : this.id,
      quotationNumber: data.quotationNumber.present
          ? data.quotationNumber.value
          : this.quotationNumber,
      serialNo: data.serialNo.present ? data.serialNo.value : this.serialNo,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      projectName: data.projectName.present
          ? data.projectName.value
          : this.projectName,
      salesperson: data.salesperson.present
          ? data.salesperson.value
          : this.salesperson,
      quotationDate: data.quotationDate.present
          ? data.quotationDate.value
          : this.quotationDate,
      taxPercent: data.taxPercent.present
          ? data.taxPercent.value
          : this.taxPercent,
      deliveryCharges: data.deliveryCharges.present
          ? data.deliveryCharges.value
          : this.deliveryCharges,
      notes: data.notes.present ? data.notes.value : this.notes,
      terms: data.terms.present ? data.terms.value : this.terms,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Quotation(')
          ..write('id: $id, ')
          ..write('quotationNumber: $quotationNumber, ')
          ..write('serialNo: $serialNo, ')
          ..write('customerName: $customerName, ')
          ..write('projectName: $projectName, ')
          ..write('salesperson: $salesperson, ')
          ..write('quotationDate: $quotationDate, ')
          ..write('taxPercent: $taxPercent, ')
          ..write('deliveryCharges: $deliveryCharges, ')
          ..write('notes: $notes, ')
          ..write('terms: $terms, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    quotationNumber,
    serialNo,
    customerName,
    projectName,
    salesperson,
    quotationDate,
    taxPercent,
    deliveryCharges,
    notes,
    terms,
    createdAt,
    modifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Quotation &&
          other.id == this.id &&
          other.quotationNumber == this.quotationNumber &&
          other.serialNo == this.serialNo &&
          other.customerName == this.customerName &&
          other.projectName == this.projectName &&
          other.salesperson == this.salesperson &&
          other.quotationDate == this.quotationDate &&
          other.taxPercent == this.taxPercent &&
          other.deliveryCharges == this.deliveryCharges &&
          other.notes == this.notes &&
          other.terms == this.terms &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt);
}

class QuotationsCompanion extends UpdateCompanion<Quotation> {
  final Value<int> id;
  final Value<String> quotationNumber;
  final Value<String> serialNo;
  final Value<String> customerName;
  final Value<String> projectName;
  final Value<String> salesperson;
  final Value<DateTime> quotationDate;
  final Value<double> taxPercent;
  final Value<double> deliveryCharges;
  final Value<String> notes;
  final Value<String> terms;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  const QuotationsCompanion({
    this.id = const Value.absent(),
    this.quotationNumber = const Value.absent(),
    this.serialNo = const Value.absent(),
    this.customerName = const Value.absent(),
    this.projectName = const Value.absent(),
    this.salesperson = const Value.absent(),
    this.quotationDate = const Value.absent(),
    this.taxPercent = const Value.absent(),
    this.deliveryCharges = const Value.absent(),
    this.notes = const Value.absent(),
    this.terms = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  });
  QuotationsCompanion.insert({
    this.id = const Value.absent(),
    required String quotationNumber,
    this.serialNo = const Value.absent(),
    this.customerName = const Value.absent(),
    this.projectName = const Value.absent(),
    this.salesperson = const Value.absent(),
    this.quotationDate = const Value.absent(),
    this.taxPercent = const Value.absent(),
    this.deliveryCharges = const Value.absent(),
    this.notes = const Value.absent(),
    this.terms = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  }) : quotationNumber = Value(quotationNumber);
  static Insertable<Quotation> custom({
    Expression<int>? id,
    Expression<String>? quotationNumber,
    Expression<String>? serialNo,
    Expression<String>? customerName,
    Expression<String>? projectName,
    Expression<String>? salesperson,
    Expression<DateTime>? quotationDate,
    Expression<double>? taxPercent,
    Expression<double>? deliveryCharges,
    Expression<String>? notes,
    Expression<String>? terms,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (quotationNumber != null) 'quotation_number': quotationNumber,
      if (serialNo != null) 'serial_no': serialNo,
      if (customerName != null) 'customer_name': customerName,
      if (projectName != null) 'project_name': projectName,
      if (salesperson != null) 'salesperson': salesperson,
      if (quotationDate != null) 'quotation_date': quotationDate,
      if (taxPercent != null) 'tax_percent': taxPercent,
      if (deliveryCharges != null) 'delivery_charges': deliveryCharges,
      if (notes != null) 'notes': notes,
      if (terms != null) 'terms': terms,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
    });
  }

  QuotationsCompanion copyWith({
    Value<int>? id,
    Value<String>? quotationNumber,
    Value<String>? serialNo,
    Value<String>? customerName,
    Value<String>? projectName,
    Value<String>? salesperson,
    Value<DateTime>? quotationDate,
    Value<double>? taxPercent,
    Value<double>? deliveryCharges,
    Value<String>? notes,
    Value<String>? terms,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
  }) {
    return QuotationsCompanion(
      id: id ?? this.id,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      serialNo: serialNo ?? this.serialNo,
      customerName: customerName ?? this.customerName,
      projectName: projectName ?? this.projectName,
      salesperson: salesperson ?? this.salesperson,
      quotationDate: quotationDate ?? this.quotationDate,
      taxPercent: taxPercent ?? this.taxPercent,
      deliveryCharges: deliveryCharges ?? this.deliveryCharges,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (quotationNumber.present) {
      map['quotation_number'] = Variable<String>(quotationNumber.value);
    }
    if (serialNo.present) {
      map['serial_no'] = Variable<String>(serialNo.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (projectName.present) {
      map['project_name'] = Variable<String>(projectName.value);
    }
    if (salesperson.present) {
      map['salesperson'] = Variable<String>(salesperson.value);
    }
    if (quotationDate.present) {
      map['quotation_date'] = Variable<DateTime>(quotationDate.value);
    }
    if (taxPercent.present) {
      map['tax_percent'] = Variable<double>(taxPercent.value);
    }
    if (deliveryCharges.present) {
      map['delivery_charges'] = Variable<double>(deliveryCharges.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (terms.present) {
      map['terms'] = Variable<String>(terms.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuotationsCompanion(')
          ..write('id: $id, ')
          ..write('quotationNumber: $quotationNumber, ')
          ..write('serialNo: $serialNo, ')
          ..write('customerName: $customerName, ')
          ..write('projectName: $projectName, ')
          ..write('salesperson: $salesperson, ')
          ..write('quotationDate: $quotationDate, ')
          ..write('taxPercent: $taxPercent, ')
          ..write('deliveryCharges: $deliveryCharges, ')
          ..write('notes: $notes, ')
          ..write('terms: $terms, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }
}

class $QuotationItemsTable extends QuotationItems
    with TableInfo<$QuotationItemsTable, QuotationItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuotationItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _quotationIdMeta = const VerificationMeta(
    'quotationId',
  );
  @override
  late final GeneratedColumn<int> quotationId = GeneratedColumn<int>(
    'quotation_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemCodeMeta = const VerificationMeta(
    'itemCode',
  );
  @override
  late final GeneratedColumn<String> itemCode = GeneratedColumn<String>(
    'item_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _taxRateMeta = const VerificationMeta(
    'taxRate',
  );
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
    'tax_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isOptionalMeta = const VerificationMeta(
    'isOptional',
  );
  @override
  late final GeneratedColumn<bool> isOptional = GeneratedColumn<bool>(
    'is_optional',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_optional" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageOffsetXMeta = const VerificationMeta(
    'imageOffsetX',
  );
  @override
  late final GeneratedColumn<double> imageOffsetX = GeneratedColumn<double>(
    'image_offset_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageOffsetYMeta = const VerificationMeta(
    'imageOffsetY',
  );
  @override
  late final GeneratedColumn<double> imageOffsetY = GeneratedColumn<double>(
    'image_offset_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageScaleXMeta = const VerificationMeta(
    'imageScaleX',
  );
  @override
  late final GeneratedColumn<double> imageScaleX = GeneratedColumn<double>(
    'image_scale_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageScaleYMeta = const VerificationMeta(
    'imageScaleY',
  );
  @override
  late final GeneratedColumn<double> imageScaleY = GeneratedColumn<double>(
    'image_scale_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    quotationId,
    productId,
    itemCode,
    itemName,
    category,
    description,
    imagePath,
    quantity,
    unitPrice,
    taxRate,
    sortOrder,
    isOptional,
    imageOffsetX,
    imageOffsetY,
    imageScaleX,
    imageScaleY,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quotation_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuotationItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('quotation_id')) {
      context.handle(
        _quotationIdMeta,
        quotationId.isAcceptableOrUnknown(
          data['quotation_id']!,
          _quotationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quotationIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('item_code')) {
      context.handle(
        _itemCodeMeta,
        itemCode.isAcceptableOrUnknown(data['item_code']!, _itemCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemCodeMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    }
    if (data.containsKey('tax_rate')) {
      context.handle(
        _taxRateMeta,
        taxRate.isAcceptableOrUnknown(data['tax_rate']!, _taxRateMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_optional')) {
      context.handle(
        _isOptionalMeta,
        isOptional.isAcceptableOrUnknown(data['is_optional']!, _isOptionalMeta),
      );
    }
    if (data.containsKey('image_offset_x')) {
      context.handle(
        _imageOffsetXMeta,
        imageOffsetX.isAcceptableOrUnknown(
          data['image_offset_x']!,
          _imageOffsetXMeta,
        ),
      );
    }
    if (data.containsKey('image_offset_y')) {
      context.handle(
        _imageOffsetYMeta,
        imageOffsetY.isAcceptableOrUnknown(
          data['image_offset_y']!,
          _imageOffsetYMeta,
        ),
      );
    }
    if (data.containsKey('image_scale_x')) {
      context.handle(
        _imageScaleXMeta,
        imageScaleX.isAcceptableOrUnknown(
          data['image_scale_x']!,
          _imageScaleXMeta,
        ),
      );
    }
    if (data.containsKey('image_scale_y')) {
      context.handle(
        _imageScaleYMeta,
        imageScaleY.isAcceptableOrUnknown(
          data['image_scale_y']!,
          _imageScaleYMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuotationItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuotationItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      quotationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quotation_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      itemCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_code'],
      )!,
      itemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      taxRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tax_rate'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isOptional: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_optional'],
      )!,
      imageOffsetX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_offset_x'],
      ),
      imageOffsetY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_offset_y'],
      ),
      imageScaleX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_scale_x'],
      ),
      imageScaleY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_scale_y'],
      ),
    );
  }

  @override
  $QuotationItemsTable createAlias(String alias) {
    return $QuotationItemsTable(attachedDatabase, alias);
  }
}

class QuotationItem extends DataClass implements Insertable<QuotationItem> {
  final int id;
  final int quotationId;
  final int? productId;
  final String itemCode;
  final String itemName;
  final String category;
  final String description;
  final String imagePath;
  final double quantity;
  final double unitPrice;
  final double taxRate;
  final int sortOrder;

  /// Optional items are shown on the quotation (with a red OPTION marker)
  /// but excluded from quantities and totals.
  final bool isOptional;

  /// PDF photo-box framing, snapshotted from the product image at the time
  /// this item was added — see the class comment above for why product
  /// data is copied rather than referenced.
  final double? imageOffsetX;
  final double? imageOffsetY;
  final double? imageScaleX;
  final double? imageScaleY;
  const QuotationItem({
    required this.id,
    required this.quotationId,
    this.productId,
    required this.itemCode,
    required this.itemName,
    required this.category,
    required this.description,
    required this.imagePath,
    required this.quantity,
    required this.unitPrice,
    required this.taxRate,
    required this.sortOrder,
    required this.isOptional,
    this.imageOffsetX,
    this.imageOffsetY,
    this.imageScaleX,
    this.imageScaleY,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['quotation_id'] = Variable<int>(quotationId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    map['item_code'] = Variable<String>(itemCode);
    map['item_name'] = Variable<String>(itemName);
    map['category'] = Variable<String>(category);
    map['description'] = Variable<String>(description);
    map['image_path'] = Variable<String>(imagePath);
    map['quantity'] = Variable<double>(quantity);
    map['unit_price'] = Variable<double>(unitPrice);
    map['tax_rate'] = Variable<double>(taxRate);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_optional'] = Variable<bool>(isOptional);
    if (!nullToAbsent || imageOffsetX != null) {
      map['image_offset_x'] = Variable<double>(imageOffsetX);
    }
    if (!nullToAbsent || imageOffsetY != null) {
      map['image_offset_y'] = Variable<double>(imageOffsetY);
    }
    if (!nullToAbsent || imageScaleX != null) {
      map['image_scale_x'] = Variable<double>(imageScaleX);
    }
    if (!nullToAbsent || imageScaleY != null) {
      map['image_scale_y'] = Variable<double>(imageScaleY);
    }
    return map;
  }

  QuotationItemsCompanion toCompanion(bool nullToAbsent) {
    return QuotationItemsCompanion(
      id: Value(id),
      quotationId: Value(quotationId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      itemCode: Value(itemCode),
      itemName: Value(itemName),
      category: Value(category),
      description: Value(description),
      imagePath: Value(imagePath),
      quantity: Value(quantity),
      unitPrice: Value(unitPrice),
      taxRate: Value(taxRate),
      sortOrder: Value(sortOrder),
      isOptional: Value(isOptional),
      imageOffsetX: imageOffsetX == null && nullToAbsent
          ? const Value.absent()
          : Value(imageOffsetX),
      imageOffsetY: imageOffsetY == null && nullToAbsent
          ? const Value.absent()
          : Value(imageOffsetY),
      imageScaleX: imageScaleX == null && nullToAbsent
          ? const Value.absent()
          : Value(imageScaleX),
      imageScaleY: imageScaleY == null && nullToAbsent
          ? const Value.absent()
          : Value(imageScaleY),
    );
  }

  factory QuotationItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuotationItem(
      id: serializer.fromJson<int>(json['id']),
      quotationId: serializer.fromJson<int>(json['quotationId']),
      productId: serializer.fromJson<int?>(json['productId']),
      itemCode: serializer.fromJson<String>(json['itemCode']),
      itemName: serializer.fromJson<String>(json['itemName']),
      category: serializer.fromJson<String>(json['category']),
      description: serializer.fromJson<String>(json['description']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      taxRate: serializer.fromJson<double>(json['taxRate']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isOptional: serializer.fromJson<bool>(json['isOptional']),
      imageOffsetX: serializer.fromJson<double?>(json['imageOffsetX']),
      imageOffsetY: serializer.fromJson<double?>(json['imageOffsetY']),
      imageScaleX: serializer.fromJson<double?>(json['imageScaleX']),
      imageScaleY: serializer.fromJson<double?>(json['imageScaleY']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'quotationId': serializer.toJson<int>(quotationId),
      'productId': serializer.toJson<int?>(productId),
      'itemCode': serializer.toJson<String>(itemCode),
      'itemName': serializer.toJson<String>(itemName),
      'category': serializer.toJson<String>(category),
      'description': serializer.toJson<String>(description),
      'imagePath': serializer.toJson<String>(imagePath),
      'quantity': serializer.toJson<double>(quantity),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'taxRate': serializer.toJson<double>(taxRate),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isOptional': serializer.toJson<bool>(isOptional),
      'imageOffsetX': serializer.toJson<double?>(imageOffsetX),
      'imageOffsetY': serializer.toJson<double?>(imageOffsetY),
      'imageScaleX': serializer.toJson<double?>(imageScaleX),
      'imageScaleY': serializer.toJson<double?>(imageScaleY),
    };
  }

  QuotationItem copyWith({
    int? id,
    int? quotationId,
    Value<int?> productId = const Value.absent(),
    String? itemCode,
    String? itemName,
    String? category,
    String? description,
    String? imagePath,
    double? quantity,
    double? unitPrice,
    double? taxRate,
    int? sortOrder,
    bool? isOptional,
    Value<double?> imageOffsetX = const Value.absent(),
    Value<double?> imageOffsetY = const Value.absent(),
    Value<double?> imageScaleX = const Value.absent(),
    Value<double?> imageScaleY = const Value.absent(),
  }) => QuotationItem(
    id: id ?? this.id,
    quotationId: quotationId ?? this.quotationId,
    productId: productId.present ? productId.value : this.productId,
    itemCode: itemCode ?? this.itemCode,
    itemName: itemName ?? this.itemName,
    category: category ?? this.category,
    description: description ?? this.description,
    imagePath: imagePath ?? this.imagePath,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
    taxRate: taxRate ?? this.taxRate,
    sortOrder: sortOrder ?? this.sortOrder,
    isOptional: isOptional ?? this.isOptional,
    imageOffsetX: imageOffsetX.present ? imageOffsetX.value : this.imageOffsetX,
    imageOffsetY: imageOffsetY.present ? imageOffsetY.value : this.imageOffsetY,
    imageScaleX: imageScaleX.present ? imageScaleX.value : this.imageScaleX,
    imageScaleY: imageScaleY.present ? imageScaleY.value : this.imageScaleY,
  );
  QuotationItem copyWithCompanion(QuotationItemsCompanion data) {
    return QuotationItem(
      id: data.id.present ? data.id.value : this.id,
      quotationId: data.quotationId.present
          ? data.quotationId.value
          : this.quotationId,
      productId: data.productId.present ? data.productId.value : this.productId,
      itemCode: data.itemCode.present ? data.itemCode.value : this.itemCode,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      category: data.category.present ? data.category.value : this.category,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isOptional: data.isOptional.present
          ? data.isOptional.value
          : this.isOptional,
      imageOffsetX: data.imageOffsetX.present
          ? data.imageOffsetX.value
          : this.imageOffsetX,
      imageOffsetY: data.imageOffsetY.present
          ? data.imageOffsetY.value
          : this.imageOffsetY,
      imageScaleX: data.imageScaleX.present
          ? data.imageScaleX.value
          : this.imageScaleX,
      imageScaleY: data.imageScaleY.present
          ? data.imageScaleY.value
          : this.imageScaleY,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuotationItem(')
          ..write('id: $id, ')
          ..write('quotationId: $quotationId, ')
          ..write('productId: $productId, ')
          ..write('itemCode: $itemCode, ')
          ..write('itemName: $itemName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('taxRate: $taxRate, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isOptional: $isOptional, ')
          ..write('imageOffsetX: $imageOffsetX, ')
          ..write('imageOffsetY: $imageOffsetY, ')
          ..write('imageScaleX: $imageScaleX, ')
          ..write('imageScaleY: $imageScaleY')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    quotationId,
    productId,
    itemCode,
    itemName,
    category,
    description,
    imagePath,
    quantity,
    unitPrice,
    taxRate,
    sortOrder,
    isOptional,
    imageOffsetX,
    imageOffsetY,
    imageScaleX,
    imageScaleY,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuotationItem &&
          other.id == this.id &&
          other.quotationId == this.quotationId &&
          other.productId == this.productId &&
          other.itemCode == this.itemCode &&
          other.itemName == this.itemName &&
          other.category == this.category &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.taxRate == this.taxRate &&
          other.sortOrder == this.sortOrder &&
          other.isOptional == this.isOptional &&
          other.imageOffsetX == this.imageOffsetX &&
          other.imageOffsetY == this.imageOffsetY &&
          other.imageScaleX == this.imageScaleX &&
          other.imageScaleY == this.imageScaleY);
}

class QuotationItemsCompanion extends UpdateCompanion<QuotationItem> {
  final Value<int> id;
  final Value<int> quotationId;
  final Value<int?> productId;
  final Value<String> itemCode;
  final Value<String> itemName;
  final Value<String> category;
  final Value<String> description;
  final Value<String> imagePath;
  final Value<double> quantity;
  final Value<double> unitPrice;
  final Value<double> taxRate;
  final Value<int> sortOrder;
  final Value<bool> isOptional;
  final Value<double?> imageOffsetX;
  final Value<double?> imageOffsetY;
  final Value<double?> imageScaleX;
  final Value<double?> imageScaleY;
  const QuotationItemsCompanion({
    this.id = const Value.absent(),
    this.quotationId = const Value.absent(),
    this.productId = const Value.absent(),
    this.itemCode = const Value.absent(),
    this.itemName = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isOptional = const Value.absent(),
    this.imageOffsetX = const Value.absent(),
    this.imageOffsetY = const Value.absent(),
    this.imageScaleX = const Value.absent(),
    this.imageScaleY = const Value.absent(),
  });
  QuotationItemsCompanion.insert({
    this.id = const Value.absent(),
    required int quotationId,
    this.productId = const Value.absent(),
    required String itemCode,
    this.itemName = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isOptional = const Value.absent(),
    this.imageOffsetX = const Value.absent(),
    this.imageOffsetY = const Value.absent(),
    this.imageScaleX = const Value.absent(),
    this.imageScaleY = const Value.absent(),
  }) : quotationId = Value(quotationId),
       itemCode = Value(itemCode);
  static Insertable<QuotationItem> custom({
    Expression<int>? id,
    Expression<int>? quotationId,
    Expression<int>? productId,
    Expression<String>? itemCode,
    Expression<String>? itemName,
    Expression<String>? category,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<double>? quantity,
    Expression<double>? unitPrice,
    Expression<double>? taxRate,
    Expression<int>? sortOrder,
    Expression<bool>? isOptional,
    Expression<double>? imageOffsetX,
    Expression<double>? imageOffsetY,
    Expression<double>? imageScaleX,
    Expression<double>? imageScaleY,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (quotationId != null) 'quotation_id': quotationId,
      if (productId != null) 'product_id': productId,
      if (itemCode != null) 'item_code': itemCode,
      if (itemName != null) 'item_name': itemName,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (taxRate != null) 'tax_rate': taxRate,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isOptional != null) 'is_optional': isOptional,
      if (imageOffsetX != null) 'image_offset_x': imageOffsetX,
      if (imageOffsetY != null) 'image_offset_y': imageOffsetY,
      if (imageScaleX != null) 'image_scale_x': imageScaleX,
      if (imageScaleY != null) 'image_scale_y': imageScaleY,
    });
  }

  QuotationItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? quotationId,
    Value<int?>? productId,
    Value<String>? itemCode,
    Value<String>? itemName,
    Value<String>? category,
    Value<String>? description,
    Value<String>? imagePath,
    Value<double>? quantity,
    Value<double>? unitPrice,
    Value<double>? taxRate,
    Value<int>? sortOrder,
    Value<bool>? isOptional,
    Value<double?>? imageOffsetX,
    Value<double?>? imageOffsetY,
    Value<double?>? imageScaleX,
    Value<double?>? imageScaleY,
  }) {
    return QuotationItemsCompanion(
      id: id ?? this.id,
      quotationId: quotationId ?? this.quotationId,
      productId: productId ?? this.productId,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
      sortOrder: sortOrder ?? this.sortOrder,
      isOptional: isOptional ?? this.isOptional,
      imageOffsetX: imageOffsetX ?? this.imageOffsetX,
      imageOffsetY: imageOffsetY ?? this.imageOffsetY,
      imageScaleX: imageScaleX ?? this.imageScaleX,
      imageScaleY: imageScaleY ?? this.imageScaleY,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (quotationId.present) {
      map['quotation_id'] = Variable<int>(quotationId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (itemCode.present) {
      map['item_code'] = Variable<String>(itemCode.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (taxRate.present) {
      map['tax_rate'] = Variable<double>(taxRate.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isOptional.present) {
      map['is_optional'] = Variable<bool>(isOptional.value);
    }
    if (imageOffsetX.present) {
      map['image_offset_x'] = Variable<double>(imageOffsetX.value);
    }
    if (imageOffsetY.present) {
      map['image_offset_y'] = Variable<double>(imageOffsetY.value);
    }
    if (imageScaleX.present) {
      map['image_scale_x'] = Variable<double>(imageScaleX.value);
    }
    if (imageScaleY.present) {
      map['image_scale_y'] = Variable<double>(imageScaleY.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuotationItemsCompanion(')
          ..write('id: $id, ')
          ..write('quotationId: $quotationId, ')
          ..write('productId: $productId, ')
          ..write('itemCode: $itemCode, ')
          ..write('itemName: $itemName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('taxRate: $taxRate, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isOptional: $isOptional, ')
          ..write('imageOffsetX: $imageOffsetX, ')
          ..write('imageOffsetY: $imageOffsetY, ')
          ..write('imageScaleX: $imageScaleX, ')
          ..write('imageScaleY: $imageScaleY')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompanyInfosTable extends CompanyInfos
    with TableInfo<$CompanyInfosTable, CompanyInfo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompanyInfosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Workplace Inspirations'),
  );
  static const VerificationMeta _logoPathMeta = const VerificationMeta(
    'logoPath',
  );
  @override
  late final GeneratedColumn<String> logoPath = GeneratedColumn<String>(
    'logo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _websiteMeta = const VerificationMeta(
    'website',
  );
  @override
  late final GeneratedColumn<String> website = GeneratedColumn<String>(
    'website',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _headOfficeLabelMeta = const VerificationMeta(
    'headOfficeLabel',
  );
  @override
  late final GeneratedColumn<String> headOfficeLabel = GeneratedColumn<String>(
    'head_office_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Karachi Head Office'),
  );
  static const VerificationMeta _headOfficeAddressMeta = const VerificationMeta(
    'headOfficeAddress',
  );
  @override
  late final GeneratedColumn<String> headOfficeAddress =
      GeneratedColumn<String>(
        'head_office_address',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _headOfficeTelMeta = const VerificationMeta(
    'headOfficeTel',
  );
  @override
  late final GeneratedColumn<String> headOfficeTel = GeneratedColumn<String>(
    'head_office_tel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _branchOfficeLabelMeta = const VerificationMeta(
    'branchOfficeLabel',
  );
  @override
  late final GeneratedColumn<String> branchOfficeLabel =
      GeneratedColumn<String>(
        'branch_office_label',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('Lahore Office'),
      );
  static const VerificationMeta _branchOfficeAddressMeta =
      const VerificationMeta('branchOfficeAddress');
  @override
  late final GeneratedColumn<String> branchOfficeAddress =
      GeneratedColumn<String>(
        'branch_office_address',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _branchOfficeTelMeta = const VerificationMeta(
    'branchOfficeTel',
  );
  @override
  late final GeneratedColumn<String> branchOfficeTel = GeneratedColumn<String>(
    'branch_office_tel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ntnMeta = const VerificationMeta('ntn');
  @override
  late final GeneratedColumn<String> ntn = GeneratedColumn<String>(
    'ntn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _strnMeta = const VerificationMeta('strn');
  @override
  late final GeneratedColumn<String> strn = GeneratedColumn<String>(
    'strn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    logoPath,
    phone,
    email,
    website,
    headOfficeLabel,
    headOfficeAddress,
    headOfficeTel,
    branchOfficeLabel,
    branchOfficeAddress,
    branchOfficeTel,
    ntn,
    strn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'company_infos';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompanyInfo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('logo_path')) {
      context.handle(
        _logoPathMeta,
        logoPath.isAcceptableOrUnknown(data['logo_path']!, _logoPathMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('website')) {
      context.handle(
        _websiteMeta,
        website.isAcceptableOrUnknown(data['website']!, _websiteMeta),
      );
    }
    if (data.containsKey('head_office_label')) {
      context.handle(
        _headOfficeLabelMeta,
        headOfficeLabel.isAcceptableOrUnknown(
          data['head_office_label']!,
          _headOfficeLabelMeta,
        ),
      );
    }
    if (data.containsKey('head_office_address')) {
      context.handle(
        _headOfficeAddressMeta,
        headOfficeAddress.isAcceptableOrUnknown(
          data['head_office_address']!,
          _headOfficeAddressMeta,
        ),
      );
    }
    if (data.containsKey('head_office_tel')) {
      context.handle(
        _headOfficeTelMeta,
        headOfficeTel.isAcceptableOrUnknown(
          data['head_office_tel']!,
          _headOfficeTelMeta,
        ),
      );
    }
    if (data.containsKey('branch_office_label')) {
      context.handle(
        _branchOfficeLabelMeta,
        branchOfficeLabel.isAcceptableOrUnknown(
          data['branch_office_label']!,
          _branchOfficeLabelMeta,
        ),
      );
    }
    if (data.containsKey('branch_office_address')) {
      context.handle(
        _branchOfficeAddressMeta,
        branchOfficeAddress.isAcceptableOrUnknown(
          data['branch_office_address']!,
          _branchOfficeAddressMeta,
        ),
      );
    }
    if (data.containsKey('branch_office_tel')) {
      context.handle(
        _branchOfficeTelMeta,
        branchOfficeTel.isAcceptableOrUnknown(
          data['branch_office_tel']!,
          _branchOfficeTelMeta,
        ),
      );
    }
    if (data.containsKey('ntn')) {
      context.handle(
        _ntnMeta,
        ntn.isAcceptableOrUnknown(data['ntn']!, _ntnMeta),
      );
    }
    if (data.containsKey('strn')) {
      context.handle(
        _strnMeta,
        strn.isAcceptableOrUnknown(data['strn']!, _strnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CompanyInfo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompanyInfo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      logoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo_path'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      website: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}website'],
      )!,
      headOfficeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}head_office_label'],
      )!,
      headOfficeAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}head_office_address'],
      )!,
      headOfficeTel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}head_office_tel'],
      )!,
      branchOfficeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_office_label'],
      )!,
      branchOfficeAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_office_address'],
      )!,
      branchOfficeTel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_office_tel'],
      )!,
      ntn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ntn'],
      )!,
      strn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strn'],
      )!,
    );
  }

  @override
  $CompanyInfosTable createAlias(String alias) {
    return $CompanyInfosTable(attachedDatabase, alias);
  }
}

class CompanyInfo extends DataClass implements Insertable<CompanyInfo> {
  final int id;
  final String name;
  final String logoPath;
  final String phone;
  final String email;
  final String website;
  final String headOfficeLabel;
  final String headOfficeAddress;
  final String headOfficeTel;
  final String branchOfficeLabel;
  final String branchOfficeAddress;
  final String branchOfficeTel;
  final String ntn;
  final String strn;
  const CompanyInfo({
    required this.id,
    required this.name,
    required this.logoPath,
    required this.phone,
    required this.email,
    required this.website,
    required this.headOfficeLabel,
    required this.headOfficeAddress,
    required this.headOfficeTel,
    required this.branchOfficeLabel,
    required this.branchOfficeAddress,
    required this.branchOfficeTel,
    required this.ntn,
    required this.strn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['logo_path'] = Variable<String>(logoPath);
    map['phone'] = Variable<String>(phone);
    map['email'] = Variable<String>(email);
    map['website'] = Variable<String>(website);
    map['head_office_label'] = Variable<String>(headOfficeLabel);
    map['head_office_address'] = Variable<String>(headOfficeAddress);
    map['head_office_tel'] = Variable<String>(headOfficeTel);
    map['branch_office_label'] = Variable<String>(branchOfficeLabel);
    map['branch_office_address'] = Variable<String>(branchOfficeAddress);
    map['branch_office_tel'] = Variable<String>(branchOfficeTel);
    map['ntn'] = Variable<String>(ntn);
    map['strn'] = Variable<String>(strn);
    return map;
  }

  CompanyInfosCompanion toCompanion(bool nullToAbsent) {
    return CompanyInfosCompanion(
      id: Value(id),
      name: Value(name),
      logoPath: Value(logoPath),
      phone: Value(phone),
      email: Value(email),
      website: Value(website),
      headOfficeLabel: Value(headOfficeLabel),
      headOfficeAddress: Value(headOfficeAddress),
      headOfficeTel: Value(headOfficeTel),
      branchOfficeLabel: Value(branchOfficeLabel),
      branchOfficeAddress: Value(branchOfficeAddress),
      branchOfficeTel: Value(branchOfficeTel),
      ntn: Value(ntn),
      strn: Value(strn),
    );
  }

  factory CompanyInfo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompanyInfo(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      logoPath: serializer.fromJson<String>(json['logoPath']),
      phone: serializer.fromJson<String>(json['phone']),
      email: serializer.fromJson<String>(json['email']),
      website: serializer.fromJson<String>(json['website']),
      headOfficeLabel: serializer.fromJson<String>(json['headOfficeLabel']),
      headOfficeAddress: serializer.fromJson<String>(json['headOfficeAddress']),
      headOfficeTel: serializer.fromJson<String>(json['headOfficeTel']),
      branchOfficeLabel: serializer.fromJson<String>(json['branchOfficeLabel']),
      branchOfficeAddress: serializer.fromJson<String>(
        json['branchOfficeAddress'],
      ),
      branchOfficeTel: serializer.fromJson<String>(json['branchOfficeTel']),
      ntn: serializer.fromJson<String>(json['ntn']),
      strn: serializer.fromJson<String>(json['strn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'logoPath': serializer.toJson<String>(logoPath),
      'phone': serializer.toJson<String>(phone),
      'email': serializer.toJson<String>(email),
      'website': serializer.toJson<String>(website),
      'headOfficeLabel': serializer.toJson<String>(headOfficeLabel),
      'headOfficeAddress': serializer.toJson<String>(headOfficeAddress),
      'headOfficeTel': serializer.toJson<String>(headOfficeTel),
      'branchOfficeLabel': serializer.toJson<String>(branchOfficeLabel),
      'branchOfficeAddress': serializer.toJson<String>(branchOfficeAddress),
      'branchOfficeTel': serializer.toJson<String>(branchOfficeTel),
      'ntn': serializer.toJson<String>(ntn),
      'strn': serializer.toJson<String>(strn),
    };
  }

  CompanyInfo copyWith({
    int? id,
    String? name,
    String? logoPath,
    String? phone,
    String? email,
    String? website,
    String? headOfficeLabel,
    String? headOfficeAddress,
    String? headOfficeTel,
    String? branchOfficeLabel,
    String? branchOfficeAddress,
    String? branchOfficeTel,
    String? ntn,
    String? strn,
  }) => CompanyInfo(
    id: id ?? this.id,
    name: name ?? this.name,
    logoPath: logoPath ?? this.logoPath,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    website: website ?? this.website,
    headOfficeLabel: headOfficeLabel ?? this.headOfficeLabel,
    headOfficeAddress: headOfficeAddress ?? this.headOfficeAddress,
    headOfficeTel: headOfficeTel ?? this.headOfficeTel,
    branchOfficeLabel: branchOfficeLabel ?? this.branchOfficeLabel,
    branchOfficeAddress: branchOfficeAddress ?? this.branchOfficeAddress,
    branchOfficeTel: branchOfficeTel ?? this.branchOfficeTel,
    ntn: ntn ?? this.ntn,
    strn: strn ?? this.strn,
  );
  CompanyInfo copyWithCompanion(CompanyInfosCompanion data) {
    return CompanyInfo(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      logoPath: data.logoPath.present ? data.logoPath.value : this.logoPath,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      website: data.website.present ? data.website.value : this.website,
      headOfficeLabel: data.headOfficeLabel.present
          ? data.headOfficeLabel.value
          : this.headOfficeLabel,
      headOfficeAddress: data.headOfficeAddress.present
          ? data.headOfficeAddress.value
          : this.headOfficeAddress,
      headOfficeTel: data.headOfficeTel.present
          ? data.headOfficeTel.value
          : this.headOfficeTel,
      branchOfficeLabel: data.branchOfficeLabel.present
          ? data.branchOfficeLabel.value
          : this.branchOfficeLabel,
      branchOfficeAddress: data.branchOfficeAddress.present
          ? data.branchOfficeAddress.value
          : this.branchOfficeAddress,
      branchOfficeTel: data.branchOfficeTel.present
          ? data.branchOfficeTel.value
          : this.branchOfficeTel,
      ntn: data.ntn.present ? data.ntn.value : this.ntn,
      strn: data.strn.present ? data.strn.value : this.strn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompanyInfo(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('logoPath: $logoPath, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('website: $website, ')
          ..write('headOfficeLabel: $headOfficeLabel, ')
          ..write('headOfficeAddress: $headOfficeAddress, ')
          ..write('headOfficeTel: $headOfficeTel, ')
          ..write('branchOfficeLabel: $branchOfficeLabel, ')
          ..write('branchOfficeAddress: $branchOfficeAddress, ')
          ..write('branchOfficeTel: $branchOfficeTel, ')
          ..write('ntn: $ntn, ')
          ..write('strn: $strn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    logoPath,
    phone,
    email,
    website,
    headOfficeLabel,
    headOfficeAddress,
    headOfficeTel,
    branchOfficeLabel,
    branchOfficeAddress,
    branchOfficeTel,
    ntn,
    strn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompanyInfo &&
          other.id == this.id &&
          other.name == this.name &&
          other.logoPath == this.logoPath &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.website == this.website &&
          other.headOfficeLabel == this.headOfficeLabel &&
          other.headOfficeAddress == this.headOfficeAddress &&
          other.headOfficeTel == this.headOfficeTel &&
          other.branchOfficeLabel == this.branchOfficeLabel &&
          other.branchOfficeAddress == this.branchOfficeAddress &&
          other.branchOfficeTel == this.branchOfficeTel &&
          other.ntn == this.ntn &&
          other.strn == this.strn);
}

class CompanyInfosCompanion extends UpdateCompanion<CompanyInfo> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> logoPath;
  final Value<String> phone;
  final Value<String> email;
  final Value<String> website;
  final Value<String> headOfficeLabel;
  final Value<String> headOfficeAddress;
  final Value<String> headOfficeTel;
  final Value<String> branchOfficeLabel;
  final Value<String> branchOfficeAddress;
  final Value<String> branchOfficeTel;
  final Value<String> ntn;
  final Value<String> strn;
  const CompanyInfosCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.website = const Value.absent(),
    this.headOfficeLabel = const Value.absent(),
    this.headOfficeAddress = const Value.absent(),
    this.headOfficeTel = const Value.absent(),
    this.branchOfficeLabel = const Value.absent(),
    this.branchOfficeAddress = const Value.absent(),
    this.branchOfficeTel = const Value.absent(),
    this.ntn = const Value.absent(),
    this.strn = const Value.absent(),
  });
  CompanyInfosCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.website = const Value.absent(),
    this.headOfficeLabel = const Value.absent(),
    this.headOfficeAddress = const Value.absent(),
    this.headOfficeTel = const Value.absent(),
    this.branchOfficeLabel = const Value.absent(),
    this.branchOfficeAddress = const Value.absent(),
    this.branchOfficeTel = const Value.absent(),
    this.ntn = const Value.absent(),
    this.strn = const Value.absent(),
  });
  static Insertable<CompanyInfo> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? logoPath,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? website,
    Expression<String>? headOfficeLabel,
    Expression<String>? headOfficeAddress,
    Expression<String>? headOfficeTel,
    Expression<String>? branchOfficeLabel,
    Expression<String>? branchOfficeAddress,
    Expression<String>? branchOfficeTel,
    Expression<String>? ntn,
    Expression<String>? strn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (logoPath != null) 'logo_path': logoPath,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (website != null) 'website': website,
      if (headOfficeLabel != null) 'head_office_label': headOfficeLabel,
      if (headOfficeAddress != null) 'head_office_address': headOfficeAddress,
      if (headOfficeTel != null) 'head_office_tel': headOfficeTel,
      if (branchOfficeLabel != null) 'branch_office_label': branchOfficeLabel,
      if (branchOfficeAddress != null)
        'branch_office_address': branchOfficeAddress,
      if (branchOfficeTel != null) 'branch_office_tel': branchOfficeTel,
      if (ntn != null) 'ntn': ntn,
      if (strn != null) 'strn': strn,
    });
  }

  CompanyInfosCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? logoPath,
    Value<String>? phone,
    Value<String>? email,
    Value<String>? website,
    Value<String>? headOfficeLabel,
    Value<String>? headOfficeAddress,
    Value<String>? headOfficeTel,
    Value<String>? branchOfficeLabel,
    Value<String>? branchOfficeAddress,
    Value<String>? branchOfficeTel,
    Value<String>? ntn,
    Value<String>? strn,
  }) {
    return CompanyInfosCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      logoPath: logoPath ?? this.logoPath,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      website: website ?? this.website,
      headOfficeLabel: headOfficeLabel ?? this.headOfficeLabel,
      headOfficeAddress: headOfficeAddress ?? this.headOfficeAddress,
      headOfficeTel: headOfficeTel ?? this.headOfficeTel,
      branchOfficeLabel: branchOfficeLabel ?? this.branchOfficeLabel,
      branchOfficeAddress: branchOfficeAddress ?? this.branchOfficeAddress,
      branchOfficeTel: branchOfficeTel ?? this.branchOfficeTel,
      ntn: ntn ?? this.ntn,
      strn: strn ?? this.strn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (logoPath.present) {
      map['logo_path'] = Variable<String>(logoPath.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (website.present) {
      map['website'] = Variable<String>(website.value);
    }
    if (headOfficeLabel.present) {
      map['head_office_label'] = Variable<String>(headOfficeLabel.value);
    }
    if (headOfficeAddress.present) {
      map['head_office_address'] = Variable<String>(headOfficeAddress.value);
    }
    if (headOfficeTel.present) {
      map['head_office_tel'] = Variable<String>(headOfficeTel.value);
    }
    if (branchOfficeLabel.present) {
      map['branch_office_label'] = Variable<String>(branchOfficeLabel.value);
    }
    if (branchOfficeAddress.present) {
      map['branch_office_address'] = Variable<String>(
        branchOfficeAddress.value,
      );
    }
    if (branchOfficeTel.present) {
      map['branch_office_tel'] = Variable<String>(branchOfficeTel.value);
    }
    if (ntn.present) {
      map['ntn'] = Variable<String>(ntn.value);
    }
    if (strn.present) {
      map['strn'] = Variable<String>(strn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompanyInfosCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('logoPath: $logoPath, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('website: $website, ')
          ..write('headOfficeLabel: $headOfficeLabel, ')
          ..write('headOfficeAddress: $headOfficeAddress, ')
          ..write('headOfficeTel: $headOfficeTel, ')
          ..write('branchOfficeLabel: $branchOfficeLabel, ')
          ..write('branchOfficeAddress: $branchOfficeAddress, ')
          ..write('branchOfficeTel: $branchOfficeTel, ')
          ..write('ntn: $ntn, ')
          ..write('strn: $strn')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductImagesTable productImages = $ProductImagesTable(this);
  late final $QuotationsTable quotations = $QuotationsTable(this);
  late final $QuotationItemsTable quotationItems = $QuotationItemsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $CompanyInfosTable companyInfos = $CompanyInfosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    products,
    productImages,
    quotations,
    quotationItems,
    settings,
    companyInfos,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      required String name,
      Value<String> description,
      Value<DateTime> createdAt,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<DateTime> createdAt,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                description: description,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                description: description,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      Value<int> id,
      required String productCode,
      required String name,
      required int categoryId,
      Value<String> description,
      Value<String> brand,
      Value<String> material,
      Value<String> color,
      Value<String> dimensions,
      Value<String> unit,
      Value<String> warranty,
      Value<String> videoLink,
      Value<double> costPrice,
      Value<double> sellingPrice,
      Value<double> taxRate,
      Value<int> stock,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<int> id,
      Value<String> productCode,
      Value<String> name,
      Value<int> categoryId,
      Value<String> description,
      Value<String> brand,
      Value<String> material,
      Value<String> color,
      Value<String> dimensions,
      Value<String> unit,
      Value<String> warranty,
      Value<String> videoLink,
      Value<double> costPrice,
      Value<double> sellingPrice,
      Value<double> taxRate,
      Value<int> stock,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
    });

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productCode => $composableBuilder(
    column: $table.productCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimensions => $composableBuilder(
    column: $table.dimensions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warranty => $composableBuilder(
    column: $table.warranty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoLink => $composableBuilder(
    column: $table.videoLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productCode => $composableBuilder(
    column: $table.productCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimensions => $composableBuilder(
    column: $table.dimensions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warranty => $composableBuilder(
    column: $table.warranty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoLink => $composableBuilder(
    column: $table.videoLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productCode => $composableBuilder(
    column: $table.productCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get material =>
      $composableBuilder(column: $table.material, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get dimensions => $composableBuilder(
    column: $table.dimensions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get warranty =>
      $composableBuilder(column: $table.warranty, builder: (column) => column);

  GeneratedColumn<String> get videoLink =>
      $composableBuilder(column: $table.videoLink, builder: (column) => column);

  GeneratedColumn<double> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<int> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
          Product,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> productCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> material = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> dimensions = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> warranty = const Value.absent(),
                Value<String> videoLink = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<int> stock = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                productCode: productCode,
                name: name,
                categoryId: categoryId,
                description: description,
                brand: brand,
                material: material,
                color: color,
                dimensions: dimensions,
                unit: unit,
                warranty: warranty,
                videoLink: videoLink,
                costPrice: costPrice,
                sellingPrice: sellingPrice,
                taxRate: taxRate,
                stock: stock,
                isActive: isActive,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String productCode,
                required String name,
                required int categoryId,
                Value<String> description = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> material = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> dimensions = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> warranty = const Value.absent(),
                Value<String> videoLink = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<int> stock = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                productCode: productCode,
                name: name,
                categoryId: categoryId,
                description: description,
                brand: brand,
                material: material,
                color: color,
                dimensions: dimensions,
                unit: unit,
                warranty: warranty,
                videoLink: videoLink,
                costPrice: costPrice,
                sellingPrice: sellingPrice,
                taxRate: taxRate,
                stock: stock,
                isActive: isActive,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
      Product,
      PrefetchHooks Function()
    >;
typedef $$ProductImagesTableCreateCompanionBuilder =
    ProductImagesCompanion Function({
      Value<int> id,
      required int productId,
      required String path,
      Value<int> sortOrder,
      Value<double?> offsetX,
      Value<double?> offsetY,
      Value<double?> scaleX,
      Value<double?> scaleY,
    });
typedef $$ProductImagesTableUpdateCompanionBuilder =
    ProductImagesCompanion Function({
      Value<int> id,
      Value<int> productId,
      Value<String> path,
      Value<int> sortOrder,
      Value<double?> offsetX,
      Value<double?> offsetY,
      Value<double?> scaleX,
      Value<double?> scaleY,
    });

class $$ProductImagesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductImagesTable> {
  $$ProductImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offsetX => $composableBuilder(
    column: $table.offsetX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offsetY => $composableBuilder(
    column: $table.offsetY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scaleX => $composableBuilder(
    column: $table.scaleX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scaleY => $composableBuilder(
    column: $table.scaleY,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductImagesTable> {
  $$ProductImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offsetX => $composableBuilder(
    column: $table.offsetX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offsetY => $composableBuilder(
    column: $table.offsetY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scaleX => $composableBuilder(
    column: $table.scaleX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scaleY => $composableBuilder(
    column: $table.scaleY,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductImagesTable> {
  $$ProductImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<double> get offsetX =>
      $composableBuilder(column: $table.offsetX, builder: (column) => column);

  GeneratedColumn<double> get offsetY =>
      $composableBuilder(column: $table.offsetY, builder: (column) => column);

  GeneratedColumn<double> get scaleX =>
      $composableBuilder(column: $table.scaleX, builder: (column) => column);

  GeneratedColumn<double> get scaleY =>
      $composableBuilder(column: $table.scaleY, builder: (column) => column);
}

class $$ProductImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductImagesTable,
          ProductImage,
          $$ProductImagesTableFilterComposer,
          $$ProductImagesTableOrderingComposer,
          $$ProductImagesTableAnnotationComposer,
          $$ProductImagesTableCreateCompanionBuilder,
          $$ProductImagesTableUpdateCompanionBuilder,
          (
            ProductImage,
            BaseReferences<_$AppDatabase, $ProductImagesTable, ProductImage>,
          ),
          ProductImage,
          PrefetchHooks Function()
        > {
  $$ProductImagesTableTableManager(_$AppDatabase db, $ProductImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<double?> offsetX = const Value.absent(),
                Value<double?> offsetY = const Value.absent(),
                Value<double?> scaleX = const Value.absent(),
                Value<double?> scaleY = const Value.absent(),
              }) => ProductImagesCompanion(
                id: id,
                productId: productId,
                path: path,
                sortOrder: sortOrder,
                offsetX: offsetX,
                offsetY: offsetY,
                scaleX: scaleX,
                scaleY: scaleY,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required String path,
                Value<int> sortOrder = const Value.absent(),
                Value<double?> offsetX = const Value.absent(),
                Value<double?> offsetY = const Value.absent(),
                Value<double?> scaleX = const Value.absent(),
                Value<double?> scaleY = const Value.absent(),
              }) => ProductImagesCompanion.insert(
                id: id,
                productId: productId,
                path: path,
                sortOrder: sortOrder,
                offsetX: offsetX,
                offsetY: offsetY,
                scaleX: scaleX,
                scaleY: scaleY,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductImagesTable,
      ProductImage,
      $$ProductImagesTableFilterComposer,
      $$ProductImagesTableOrderingComposer,
      $$ProductImagesTableAnnotationComposer,
      $$ProductImagesTableCreateCompanionBuilder,
      $$ProductImagesTableUpdateCompanionBuilder,
      (
        ProductImage,
        BaseReferences<_$AppDatabase, $ProductImagesTable, ProductImage>,
      ),
      ProductImage,
      PrefetchHooks Function()
    >;
typedef $$QuotationsTableCreateCompanionBuilder =
    QuotationsCompanion Function({
      Value<int> id,
      required String quotationNumber,
      Value<String> serialNo,
      Value<String> customerName,
      Value<String> projectName,
      Value<String> salesperson,
      Value<DateTime> quotationDate,
      Value<double> taxPercent,
      Value<double> deliveryCharges,
      Value<String> notes,
      Value<String> terms,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
    });
typedef $$QuotationsTableUpdateCompanionBuilder =
    QuotationsCompanion Function({
      Value<int> id,
      Value<String> quotationNumber,
      Value<String> serialNo,
      Value<String> customerName,
      Value<String> projectName,
      Value<String> salesperson,
      Value<DateTime> quotationDate,
      Value<double> taxPercent,
      Value<double> deliveryCharges,
      Value<String> notes,
      Value<String> terms,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
    });

class $$QuotationsTableFilterComposer
    extends Composer<_$AppDatabase, $QuotationsTable> {
  $$QuotationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quotationNumber => $composableBuilder(
    column: $table.quotationNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNo => $composableBuilder(
    column: $table.serialNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectName => $composableBuilder(
    column: $table.projectName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get salesperson => $composableBuilder(
    column: $table.salesperson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get quotationDate => $composableBuilder(
    column: $table.quotationDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxPercent => $composableBuilder(
    column: $table.taxPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deliveryCharges => $composableBuilder(
    column: $table.deliveryCharges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get terms => $composableBuilder(
    column: $table.terms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuotationsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuotationsTable> {
  $$QuotationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quotationNumber => $composableBuilder(
    column: $table.quotationNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNo => $composableBuilder(
    column: $table.serialNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectName => $composableBuilder(
    column: $table.projectName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salesperson => $composableBuilder(
    column: $table.salesperson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get quotationDate => $composableBuilder(
    column: $table.quotationDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxPercent => $composableBuilder(
    column: $table.taxPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deliveryCharges => $composableBuilder(
    column: $table.deliveryCharges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get terms => $composableBuilder(
    column: $table.terms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuotationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuotationsTable> {
  $$QuotationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get quotationNumber => $composableBuilder(
    column: $table.quotationNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serialNo =>
      $composableBuilder(column: $table.serialNo, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectName => $composableBuilder(
    column: $table.projectName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get salesperson => $composableBuilder(
    column: $table.salesperson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get quotationDate => $composableBuilder(
    column: $table.quotationDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get taxPercent => $composableBuilder(
    column: $table.taxPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get deliveryCharges => $composableBuilder(
    column: $table.deliveryCharges,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get terms =>
      $composableBuilder(column: $table.terms, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$QuotationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuotationsTable,
          Quotation,
          $$QuotationsTableFilterComposer,
          $$QuotationsTableOrderingComposer,
          $$QuotationsTableAnnotationComposer,
          $$QuotationsTableCreateCompanionBuilder,
          $$QuotationsTableUpdateCompanionBuilder,
          (
            Quotation,
            BaseReferences<_$AppDatabase, $QuotationsTable, Quotation>,
          ),
          Quotation,
          PrefetchHooks Function()
        > {
  $$QuotationsTableTableManager(_$AppDatabase db, $QuotationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuotationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuotationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuotationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> quotationNumber = const Value.absent(),
                Value<String> serialNo = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> projectName = const Value.absent(),
                Value<String> salesperson = const Value.absent(),
                Value<DateTime> quotationDate = const Value.absent(),
                Value<double> taxPercent = const Value.absent(),
                Value<double> deliveryCharges = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> terms = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
              }) => QuotationsCompanion(
                id: id,
                quotationNumber: quotationNumber,
                serialNo: serialNo,
                customerName: customerName,
                projectName: projectName,
                salesperson: salesperson,
                quotationDate: quotationDate,
                taxPercent: taxPercent,
                deliveryCharges: deliveryCharges,
                notes: notes,
                terms: terms,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String quotationNumber,
                Value<String> serialNo = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> projectName = const Value.absent(),
                Value<String> salesperson = const Value.absent(),
                Value<DateTime> quotationDate = const Value.absent(),
                Value<double> taxPercent = const Value.absent(),
                Value<double> deliveryCharges = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> terms = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
              }) => QuotationsCompanion.insert(
                id: id,
                quotationNumber: quotationNumber,
                serialNo: serialNo,
                customerName: customerName,
                projectName: projectName,
                salesperson: salesperson,
                quotationDate: quotationDate,
                taxPercent: taxPercent,
                deliveryCharges: deliveryCharges,
                notes: notes,
                terms: terms,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuotationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuotationsTable,
      Quotation,
      $$QuotationsTableFilterComposer,
      $$QuotationsTableOrderingComposer,
      $$QuotationsTableAnnotationComposer,
      $$QuotationsTableCreateCompanionBuilder,
      $$QuotationsTableUpdateCompanionBuilder,
      (Quotation, BaseReferences<_$AppDatabase, $QuotationsTable, Quotation>),
      Quotation,
      PrefetchHooks Function()
    >;
typedef $$QuotationItemsTableCreateCompanionBuilder =
    QuotationItemsCompanion Function({
      Value<int> id,
      required int quotationId,
      Value<int?> productId,
      required String itemCode,
      Value<String> itemName,
      Value<String> category,
      Value<String> description,
      Value<String> imagePath,
      Value<double> quantity,
      Value<double> unitPrice,
      Value<double> taxRate,
      Value<int> sortOrder,
      Value<bool> isOptional,
      Value<double?> imageOffsetX,
      Value<double?> imageOffsetY,
      Value<double?> imageScaleX,
      Value<double?> imageScaleY,
    });
typedef $$QuotationItemsTableUpdateCompanionBuilder =
    QuotationItemsCompanion Function({
      Value<int> id,
      Value<int> quotationId,
      Value<int?> productId,
      Value<String> itemCode,
      Value<String> itemName,
      Value<String> category,
      Value<String> description,
      Value<String> imagePath,
      Value<double> quantity,
      Value<double> unitPrice,
      Value<double> taxRate,
      Value<int> sortOrder,
      Value<bool> isOptional,
      Value<double?> imageOffsetX,
      Value<double?> imageOffsetY,
      Value<double?> imageScaleX,
      Value<double?> imageScaleY,
    });

class $$QuotationItemsTableFilterComposer
    extends Composer<_$AppDatabase, $QuotationItemsTable> {
  $$QuotationItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quotationId => $composableBuilder(
    column: $table.quotationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOptional => $composableBuilder(
    column: $table.isOptional,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageOffsetX => $composableBuilder(
    column: $table.imageOffsetX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageOffsetY => $composableBuilder(
    column: $table.imageOffsetY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageScaleX => $composableBuilder(
    column: $table.imageScaleX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageScaleY => $composableBuilder(
    column: $table.imageScaleY,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuotationItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuotationItemsTable> {
  $$QuotationItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quotationId => $composableBuilder(
    column: $table.quotationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOptional => $composableBuilder(
    column: $table.isOptional,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageOffsetX => $composableBuilder(
    column: $table.imageOffsetX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageOffsetY => $composableBuilder(
    column: $table.imageOffsetY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageScaleX => $composableBuilder(
    column: $table.imageScaleX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageScaleY => $composableBuilder(
    column: $table.imageScaleY,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuotationItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuotationItemsTable> {
  $$QuotationItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quotationId => $composableBuilder(
    column: $table.quotationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get itemCode =>
      $composableBuilder(column: $table.itemCode, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isOptional => $composableBuilder(
    column: $table.isOptional,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageOffsetX => $composableBuilder(
    column: $table.imageOffsetX,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageOffsetY => $composableBuilder(
    column: $table.imageOffsetY,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageScaleX => $composableBuilder(
    column: $table.imageScaleX,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageScaleY => $composableBuilder(
    column: $table.imageScaleY,
    builder: (column) => column,
  );
}

class $$QuotationItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuotationItemsTable,
          QuotationItem,
          $$QuotationItemsTableFilterComposer,
          $$QuotationItemsTableOrderingComposer,
          $$QuotationItemsTableAnnotationComposer,
          $$QuotationItemsTableCreateCompanionBuilder,
          $$QuotationItemsTableUpdateCompanionBuilder,
          (
            QuotationItem,
            BaseReferences<_$AppDatabase, $QuotationItemsTable, QuotationItem>,
          ),
          QuotationItem,
          PrefetchHooks Function()
        > {
  $$QuotationItemsTableTableManager(
    _$AppDatabase db,
    $QuotationItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuotationItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuotationItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuotationItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> quotationId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<String> itemCode = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isOptional = const Value.absent(),
                Value<double?> imageOffsetX = const Value.absent(),
                Value<double?> imageOffsetY = const Value.absent(),
                Value<double?> imageScaleX = const Value.absent(),
                Value<double?> imageScaleY = const Value.absent(),
              }) => QuotationItemsCompanion(
                id: id,
                quotationId: quotationId,
                productId: productId,
                itemCode: itemCode,
                itemName: itemName,
                category: category,
                description: description,
                imagePath: imagePath,
                quantity: quantity,
                unitPrice: unitPrice,
                taxRate: taxRate,
                sortOrder: sortOrder,
                isOptional: isOptional,
                imageOffsetX: imageOffsetX,
                imageOffsetY: imageOffsetY,
                imageScaleX: imageScaleX,
                imageScaleY: imageScaleY,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int quotationId,
                Value<int?> productId = const Value.absent(),
                required String itemCode,
                Value<String> itemName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isOptional = const Value.absent(),
                Value<double?> imageOffsetX = const Value.absent(),
                Value<double?> imageOffsetY = const Value.absent(),
                Value<double?> imageScaleX = const Value.absent(),
                Value<double?> imageScaleY = const Value.absent(),
              }) => QuotationItemsCompanion.insert(
                id: id,
                quotationId: quotationId,
                productId: productId,
                itemCode: itemCode,
                itemName: itemName,
                category: category,
                description: description,
                imagePath: imagePath,
                quantity: quantity,
                unitPrice: unitPrice,
                taxRate: taxRate,
                sortOrder: sortOrder,
                isOptional: isOptional,
                imageOffsetX: imageOffsetX,
                imageOffsetY: imageOffsetY,
                imageScaleX: imageScaleX,
                imageScaleY: imageScaleY,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuotationItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuotationItemsTable,
      QuotationItem,
      $$QuotationItemsTableFilterComposer,
      $$QuotationItemsTableOrderingComposer,
      $$QuotationItemsTableAnnotationComposer,
      $$QuotationItemsTableCreateCompanionBuilder,
      $$QuotationItemsTableUpdateCompanionBuilder,
      (
        QuotationItem,
        BaseReferences<_$AppDatabase, $QuotationItemsTable, QuotationItem>,
      ),
      QuotationItem,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$CompanyInfosTableCreateCompanionBuilder =
    CompanyInfosCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> logoPath,
      Value<String> phone,
      Value<String> email,
      Value<String> website,
      Value<String> headOfficeLabel,
      Value<String> headOfficeAddress,
      Value<String> headOfficeTel,
      Value<String> branchOfficeLabel,
      Value<String> branchOfficeAddress,
      Value<String> branchOfficeTel,
      Value<String> ntn,
      Value<String> strn,
    });
typedef $$CompanyInfosTableUpdateCompanionBuilder =
    CompanyInfosCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> logoPath,
      Value<String> phone,
      Value<String> email,
      Value<String> website,
      Value<String> headOfficeLabel,
      Value<String> headOfficeAddress,
      Value<String> headOfficeTel,
      Value<String> branchOfficeLabel,
      Value<String> branchOfficeAddress,
      Value<String> branchOfficeTel,
      Value<String> ntn,
      Value<String> strn,
    });

class $$CompanyInfosTableFilterComposer
    extends Composer<_$AppDatabase, $CompanyInfosTable> {
  $$CompanyInfosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logoPath => $composableBuilder(
    column: $table.logoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headOfficeLabel => $composableBuilder(
    column: $table.headOfficeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headOfficeAddress => $composableBuilder(
    column: $table.headOfficeAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headOfficeTel => $composableBuilder(
    column: $table.headOfficeTel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchOfficeLabel => $composableBuilder(
    column: $table.branchOfficeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchOfficeAddress => $composableBuilder(
    column: $table.branchOfficeAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchOfficeTel => $composableBuilder(
    column: $table.branchOfficeTel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ntn => $composableBuilder(
    column: $table.ntn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strn => $composableBuilder(
    column: $table.strn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompanyInfosTableOrderingComposer
    extends Composer<_$AppDatabase, $CompanyInfosTable> {
  $$CompanyInfosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logoPath => $composableBuilder(
    column: $table.logoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headOfficeLabel => $composableBuilder(
    column: $table.headOfficeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headOfficeAddress => $composableBuilder(
    column: $table.headOfficeAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headOfficeTel => $composableBuilder(
    column: $table.headOfficeTel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchOfficeLabel => $composableBuilder(
    column: $table.branchOfficeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchOfficeAddress => $composableBuilder(
    column: $table.branchOfficeAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchOfficeTel => $composableBuilder(
    column: $table.branchOfficeTel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ntn => $composableBuilder(
    column: $table.ntn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strn => $composableBuilder(
    column: $table.strn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompanyInfosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompanyInfosTable> {
  $$CompanyInfosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get logoPath =>
      $composableBuilder(column: $table.logoPath, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get website =>
      $composableBuilder(column: $table.website, builder: (column) => column);

  GeneratedColumn<String> get headOfficeLabel => $composableBuilder(
    column: $table.headOfficeLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headOfficeAddress => $composableBuilder(
    column: $table.headOfficeAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headOfficeTel => $composableBuilder(
    column: $table.headOfficeTel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get branchOfficeLabel => $composableBuilder(
    column: $table.branchOfficeLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get branchOfficeAddress => $composableBuilder(
    column: $table.branchOfficeAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get branchOfficeTel => $composableBuilder(
    column: $table.branchOfficeTel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ntn =>
      $composableBuilder(column: $table.ntn, builder: (column) => column);

  GeneratedColumn<String> get strn =>
      $composableBuilder(column: $table.strn, builder: (column) => column);
}

class $$CompanyInfosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompanyInfosTable,
          CompanyInfo,
          $$CompanyInfosTableFilterComposer,
          $$CompanyInfosTableOrderingComposer,
          $$CompanyInfosTableAnnotationComposer,
          $$CompanyInfosTableCreateCompanionBuilder,
          $$CompanyInfosTableUpdateCompanionBuilder,
          (
            CompanyInfo,
            BaseReferences<_$AppDatabase, $CompanyInfosTable, CompanyInfo>,
          ),
          CompanyInfo,
          PrefetchHooks Function()
        > {
  $$CompanyInfosTableTableManager(_$AppDatabase db, $CompanyInfosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompanyInfosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompanyInfosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompanyInfosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> logoPath = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> website = const Value.absent(),
                Value<String> headOfficeLabel = const Value.absent(),
                Value<String> headOfficeAddress = const Value.absent(),
                Value<String> headOfficeTel = const Value.absent(),
                Value<String> branchOfficeLabel = const Value.absent(),
                Value<String> branchOfficeAddress = const Value.absent(),
                Value<String> branchOfficeTel = const Value.absent(),
                Value<String> ntn = const Value.absent(),
                Value<String> strn = const Value.absent(),
              }) => CompanyInfosCompanion(
                id: id,
                name: name,
                logoPath: logoPath,
                phone: phone,
                email: email,
                website: website,
                headOfficeLabel: headOfficeLabel,
                headOfficeAddress: headOfficeAddress,
                headOfficeTel: headOfficeTel,
                branchOfficeLabel: branchOfficeLabel,
                branchOfficeAddress: branchOfficeAddress,
                branchOfficeTel: branchOfficeTel,
                ntn: ntn,
                strn: strn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> logoPath = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> website = const Value.absent(),
                Value<String> headOfficeLabel = const Value.absent(),
                Value<String> headOfficeAddress = const Value.absent(),
                Value<String> headOfficeTel = const Value.absent(),
                Value<String> branchOfficeLabel = const Value.absent(),
                Value<String> branchOfficeAddress = const Value.absent(),
                Value<String> branchOfficeTel = const Value.absent(),
                Value<String> ntn = const Value.absent(),
                Value<String> strn = const Value.absent(),
              }) => CompanyInfosCompanion.insert(
                id: id,
                name: name,
                logoPath: logoPath,
                phone: phone,
                email: email,
                website: website,
                headOfficeLabel: headOfficeLabel,
                headOfficeAddress: headOfficeAddress,
                headOfficeTel: headOfficeTel,
                branchOfficeLabel: branchOfficeLabel,
                branchOfficeAddress: branchOfficeAddress,
                branchOfficeTel: branchOfficeTel,
                ntn: ntn,
                strn: strn,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompanyInfosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompanyInfosTable,
      CompanyInfo,
      $$CompanyInfosTableFilterComposer,
      $$CompanyInfosTableOrderingComposer,
      $$CompanyInfosTableAnnotationComposer,
      $$CompanyInfosTableCreateCompanionBuilder,
      $$CompanyInfosTableUpdateCompanionBuilder,
      (
        CompanyInfo,
        BaseReferences<_$AppDatabase, $CompanyInfosTable, CompanyInfo>,
      ),
      CompanyInfo,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductImagesTableTableManager get productImages =>
      $$ProductImagesTableTableManager(_db, _db.productImages);
  $$QuotationsTableTableManager get quotations =>
      $$QuotationsTableTableManager(_db, _db.quotations);
  $$QuotationItemsTableTableManager get quotationItems =>
      $$QuotationItemsTableTableManager(_db, _db.quotationItems);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$CompanyInfosTableTableManager get companyInfos =>
      $$CompanyInfosTableTableManager(_db, _db.companyInfos);
}
