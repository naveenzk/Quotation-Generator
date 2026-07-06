import 'package:drift/drift.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';

class CategoryRepository {
  CategoryRepository(this._db);
  final AppDatabase _db;

  Stream<List<Category>> watchAll({String search = ''}) {
    final query = _db.select(_db.categories)
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);
    if (search.trim().isNotEmpty) {
      query.where((c) => c.name.contains(search.trim()));
    }
    return query.watch();
  }

  Future<List<Category>> getAll() =>
      (_db.select(_db.categories)..orderBy([(c) => OrderingTerm.asc(c.name)]))
          .get();

  Future<Category?> getById(int id) =>
      (_db.select(_db.categories)..where((c) => c.id.equals(id)))
          .getSingleOrNull();

  Future<int> productCount(int categoryId) async {
    final count = _db.products.id.count();
    final query = _db.selectOnly(_db.products)
      ..addColumns([count])
      ..where(_db.products.categoryId.equals(categoryId));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<Result<Category>> create(String name, String description) =>
      guard(() async {
        final existing = await (_db.select(_db.categories)
              ..where((c) => c.name.lower().equals(name.trim().toLowerCase())))
            .getSingleOrNull();
        if (existing != null) {
          throw Exception('A category named "${name.trim()}" already exists');
        }
        return _db.into(_db.categories).insertReturning(
              CategoriesCompanion.insert(
                name: name.trim(),
                description: Value(description.trim()),
              ),
            );
      });

  Future<Result<void>> update(int id, String name, String description) =>
      guard(() async {
        final existing = await (_db.select(_db.categories)
              ..where((c) =>
                  c.name.lower().equals(name.trim().toLowerCase()) &
                  c.id.equals(id).not()))
            .getSingleOrNull();
        if (existing != null) {
          throw Exception('A category named "${name.trim()}" already exists');
        }
        await (_db.update(_db.categories)..where((c) => c.id.equals(id)))
            .write(CategoriesCompanion(
          name: Value(name.trim()),
          description: Value(description.trim()),
        ));
      });

  /// Deletes a category. Fails when products still reference it.
  Future<Result<void>> delete(int id) => guard(() async {
        final count = await productCount(id);
        if (count > 0) {
          throw Exception(
              'Cannot delete: $count product(s) belong to this category. '
              'Move or delete them first.');
        }
        await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
      });
}
