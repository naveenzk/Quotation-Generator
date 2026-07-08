import 'package:drift/drift.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';
import '../services/image_service.dart';

/// A product joined with its category name and images.
class ProductDetails {
  const ProductDetails({
    required this.product,
    required this.categoryName,
    required this.images,
  });

  final Product product;
  final String categoryName;
  final List<ProductImage> images;

  ProductImage? get primaryImageRow => images.isEmpty ? null : images.first;
  String? get primaryImage => primaryImageRow?.path;
}

enum ProductSort { nameAsc, nameDesc, priceAsc, priceDesc, newest, code }

class ProductRepository {
  ProductRepository(this._db, this._images);
  final AppDatabase _db;
  final ImageService _images;

  Stream<List<ProductDetails>> watchAll({
    String search = '',
    int? categoryId,
    ProductSort sort = ProductSort.nameAsc,
    bool includeInactive = true,
  }) {
    final query = _db.select(_db.products).join([
      innerJoin(
          _db.categories, _db.categories.id.equalsExp(_db.products.categoryId))
    ]);

    if (search.trim().isNotEmpty) {
      final s = '%${search.trim()}%';
      query.where(_db.products.name.like(s) |
          _db.products.productCode.like(s) |
          _db.products.description.like(s) |
          _db.products.brand.like(s));
    }
    if (categoryId != null) {
      query.where(_db.products.categoryId.equals(categoryId));
    }
    if (!includeInactive) {
      query.where(_db.products.isActive.equals(true));
    }

    query.orderBy(switch (sort) {
      ProductSort.nameAsc => [OrderingTerm.asc(_db.products.name)],
      ProductSort.nameDesc => [OrderingTerm.desc(_db.products.name)],
      ProductSort.priceAsc => [OrderingTerm.asc(_db.products.sellingPrice)],
      ProductSort.priceDesc => [OrderingTerm.desc(_db.products.sellingPrice)],
      ProductSort.newest => [OrderingTerm.desc(_db.products.createdAt)],
      ProductSort.code => [OrderingTerm.asc(_db.products.productCode)],
    });

    return query.watch().asyncMap((rows) async {
      final imagesByProduct = await _imagesByProduct();
      return rows.map((row) {
        final product = row.readTable(_db.products);
        return ProductDetails(
          product: product,
          categoryName: row.readTable(_db.categories).name,
          images: imagesByProduct[product.id] ?? const [],
        );
      }).toList();
    });
  }

  Future<Map<int, List<ProductImage>>> _imagesByProduct() async {
    final all = await (_db.select(_db.productImages)
          ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
        .get();
    final map = <int, List<ProductImage>>{};
    for (final img in all) {
      map.putIfAbsent(img.productId, () => []).add(img);
    }
    return map;
  }

  Future<ProductDetails?> getDetails(int id) async {
    final row = await (_db.select(_db.products).join([
      innerJoin(
          _db.categories, _db.categories.id.equalsExp(_db.products.categoryId))
    ])
          ..where(_db.products.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final images = await (_db.select(_db.productImages)
          ..where((i) => i.productId.equals(id))
          ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
        .get();
    return ProductDetails(
      product: row.readTable(_db.products),
      categoryName: row.readTable(_db.categories).name,
      images: images,
    );
  }

  Future<bool> codeExists(String code, {int? excludeId}) async {
    final query = _db.select(_db.products)
      ..where((p) => p.productCode.lower().equals(code.trim().toLowerCase()));
    final found = await query.get();
    return found.any((p) => p.id != excludeId);
  }

  /// Creates a product with images. [imageSourcePaths] are copied into the
  /// app's image directory.
  Future<Result<Product>> create(
    ProductsCompanion data,
    List<String> imageSourcePaths,
  ) =>
      guard(() async {
        return _db.transaction(() async {
          // Checked inside the transaction so two concurrent creates can't
          // both pass the check before either one inserts.
          if (await codeExists(data.productCode.value)) {
            throw Exception(
                'Product code "${data.productCode.value}" already exists');
          }
          final product = await _db.into(_db.products).insertReturning(data);
          await _addImages(product.id, imageSourcePaths, 0);
          return product;
        });
      });

  Future<Result<void>> update(
    int id,
    ProductsCompanion data, {
    List<String> newImagePaths = const [],
    List<int> removedImageIds = const [],
  }) =>
      guard(() async {
        // Files are only deleted from disk after the transaction commits —
        // deleting them mid-transaction would leave orphaned/dangling image
        // references if a later statement in the same transaction throws
        // and the DB rows get rolled back while the file is already gone.
        final pathsToDelete = <String>[];
        await _db.transaction(() async {
          // Checked inside the transaction so a concurrent update can't
          // slip the same code past this check before either one commits.
          if (data.productCode.present &&
              await codeExists(data.productCode.value, excludeId: id)) {
            throw Exception(
                'Product code "${data.productCode.value}" already exists');
          }
          await (_db.update(_db.products)..where((p) => p.id.equals(id)))
              .write(data.copyWith(modifiedAt: Value(DateTime.now())));
          for (final imgId in removedImageIds) {
            final img = await (_db.select(_db.productImages)
                  ..where((i) => i.id.equals(imgId)))
                .getSingleOrNull();
            if (img != null) {
              pathsToDelete.add(img.path);
              await (_db.delete(_db.productImages)
                    ..where((i) => i.id.equals(imgId)))
                  .go();
            }
          }
          final existing = await (_db.select(_db.productImages)
                ..where((i) => i.productId.equals(id)))
              .get();
          await _addImages(id, newImagePaths, existing.length);
        });
        for (final path in pathsToDelete) {
          await _images.deleteImage(path);
        }
      });

  /// Sets the PDF photo-box framing (pan/zoom/stretch) for one product
  /// image. Pass null to reset a value back to the default framing.
  Future<void> setImageTransform(
    int imageId, {
    double? offsetX,
    double? offsetY,
    double? scaleX,
    double? scaleY,
  }) async {
    await (_db.update(_db.productImages)..where((i) => i.id.equals(imageId)))
        .write(ProductImagesCompanion(
      offsetX: Value(offsetX),
      offsetY: Value(offsetY),
      scaleX: Value(scaleX),
      scaleY: Value(scaleY),
    ));
  }

  Future<void> _addImages(
      int productId, List<String> sourcePaths, int startOrder) async {
    var order = startOrder;
    for (final src in sourcePaths) {
      final stored = await _images.importImage(src);
      await _db.into(_db.productImages).insert(ProductImagesCompanion.insert(
            productId: productId,
            path: stored,
            sortOrder: Value(order++),
          ));
    }
  }

  Future<Result<void>> delete(int id) => guard(() async {
        final used = await (_db.select(_db.quotationItems)
              ..where((i) => i.productId.equals(id))
              ..limit(1))
            .get();
        if (used.isNotEmpty) {
          // Keep referenced products but deactivate them so history stays intact.
          await (_db.update(_db.products)..where((p) => p.id.equals(id)))
              .write(const ProductsCompanion(isActive: Value(false)));
          throw Exception(
              'Product is used in quotations and was archived instead of '
              'deleted. It will no longer appear in the catalog.');
        }
        final images = await (_db.select(_db.productImages)
              ..where((i) => i.productId.equals(id)))
            .get();
        await _db.transaction(() async {
          await (_db.delete(_db.productImages)
                ..where((i) => i.productId.equals(id)))
              .go();
          await (_db.delete(_db.products)..where((p) => p.id.equals(id))).go();
        });
        for (final img in images) {
          await _images.deleteImage(img.path);
        }
      });

  Future<Result<Product>> duplicate(int id) => guard(() async {
        final details = await getDetails(id);
        if (details == null) throw Exception('Product not found');
        final p = details.product;

        var code = '${p.productCode} (Copy)';
        var i = 2;
        while (await codeExists(code)) {
          code = '${p.productCode} (Copy $i)';
          i++;
        }

        return _db.transaction(() async {
          final copy =
              await _db.into(_db.products).insertReturning(ProductsCompanion(
                    productCode: Value(code),
                    name: Value('${p.name} (Copy)'),
                    categoryId: Value(p.categoryId),
                    description: Value(p.description),
                    brand: Value(p.brand),
                    material: Value(p.material),
                    color: Value(p.color),
                    dimensions: Value(p.dimensions),
                    unit: Value(p.unit),
                    warranty: Value(p.warranty),
                    costPrice: Value(p.costPrice),
                    sellingPrice: Value(p.sellingPrice),
                    taxRate: Value(p.taxRate),
                    stock: Value(p.stock),
                    isActive: Value(p.isActive),
                  ));
          var order = 0;
          for (final img in details.images) {
            final copied = await _images.copyImage(img.path);
            if (copied != null) {
              await _db
                  .into(_db.productImages)
                  .insert(ProductImagesCompanion.insert(
                    productId: copy.id,
                    path: copied,
                    sortOrder: Value(order++),
                    offsetX: Value(img.offsetX),
                    offsetY: Value(img.offsetY),
                    scaleX: Value(img.scaleX),
                    scaleY: Value(img.scaleY),
                  ));
            }
          }
          return copy;
        });
      });

  Future<int> count() async {
    final c = _db.products.id.count();
    final row =
        await (_db.selectOnly(_db.products)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }
}
