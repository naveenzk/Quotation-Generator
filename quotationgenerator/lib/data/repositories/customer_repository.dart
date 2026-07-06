import 'package:drift/drift.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';

class CustomerRepository {
  CustomerRepository(this._db);
  final AppDatabase _db;

  Stream<List<Customer>> watchAll({String search = ''}) {
    final query = _db.select(_db.customers)
      ..orderBy([(c) => OrderingTerm.asc(c.customerName)]);
    if (search.trim().isNotEmpty) {
      final s = '%${search.trim()}%';
      query.where((c) =>
          c.customerName.like(s) |
          c.companyName.like(s) |
          c.phone.like(s) |
          c.email.like(s) |
          c.city.like(s));
    }
    return query.watch();
  }

  Future<List<Customer>> getAll() => (_db.select(_db.customers)
        ..orderBy([(c) => OrderingTerm.asc(c.customerName)]))
      .get();

  Future<Customer?> getById(int id) =>
      (_db.select(_db.customers)..where((c) => c.id.equals(id)))
          .getSingleOrNull();

  Future<Result<Customer>> create(CustomersCompanion data) =>
      guard(() => _db.into(_db.customers).insertReturning(data));

  Future<Result<void>> update(int id, CustomersCompanion data) =>
      guard(() async {
        await (_db.update(_db.customers)..where((c) => c.id.equals(id)))
            .write(data);
      });

  Future<Result<void>> delete(int id) => guard(() async {
        final used = await (_db.select(_db.quotations)
              ..where((q) => q.customerId.equals(id))
              ..limit(1))
            .get();
        if (used.isNotEmpty) {
          throw Exception(
              'Cannot delete: this customer has quotations. Delete those '
              'quotations first.');
        }
        await (_db.delete(_db.customers)..where((c) => c.id.equals(id))).go();
      });

  /// Quotations belonging to a customer, newest first.
  Stream<List<Quotation>> watchQuotationHistory(int customerId) {
    return (_db.select(_db.quotations)
          ..where((q) => q.customerId.equals(customerId))
          ..orderBy([(q) => OrderingTerm.desc(q.quotationDate)]))
        .watch();
  }

  Future<int> count() async {
    final c = _db.customers.id.count();
    final row =
        await (_db.selectOnly(_db.customers)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }
}
