import 'package:drift/drift.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';

/// Quotation with its items.
class QuotationDetails {
  const QuotationDetails({
    required this.quotation,
    required this.items,
  });

  final Quotation quotation;
  final List<QuotationItem> items;

  /// Items that count toward totals (optional items are excluded).
  Iterable<QuotationItem> get billableItems =>
      items.where((i) => !i.isOptional);

  double get subtotal => billableItems.fold(
      0, (sum, i) => sum + _lineTotal(i.quantity, i.unitPrice, i.discount));

  double get totalDiscount => billableItems.fold(
      0, (sum, i) => sum + i.quantity * i.unitPrice * (i.discount / 100));

  double get taxAmount => subtotal * (quotation.taxPercent / 100);

  double get grandTotal => subtotal + taxAmount + quotation.deliveryCharges;

  static double _lineTotal(double qty, double price, double discountPct) =>
      qty * price * (1 - discountPct / 100);
}

/// Summary row for list views (avoids loading all items).
class QuotationSummary {
  const QuotationSummary({
    required this.quotation,
    required this.itemCount,
    required this.total,
  });

  final Quotation quotation;
  final int itemCount;
  final double total;

  String get customerName => quotation.customerName;
}

class QuotationRepository {
  QuotationRepository(this._db);
  final AppDatabase _db;

  static const _numberPadWidth = 3;

  /// Generates the next quotation number, e.g. prefix "KARWI" -> KARWI966.
  Future<String> nextQuotationNumber(String prefix) async {
    final all = await _db.select(_db.quotations).get();
    var maxN = 0;
    for (final q in all) {
      final match =
          RegExp(r'(\d+)\s*$').firstMatch(q.quotationNumber.trim());
      if (match != null && q.quotationNumber.startsWith(prefix)) {
        final n = int.tryParse(match.group(1)!) ?? 0;
        if (n > maxN) maxN = n;
      }
    }
    final next = maxN + 1;
    return '$prefix${next.toString().padLeft(_numberPadWidth, '0')}';
  }

  /// Serial like `0965-UJ` from the quotation number + customer initials.
  static String buildSerial(String quotationNumber, String customerName) {
    final digits =
        RegExp(r'(\d+)\s*$').firstMatch(quotationNumber)?.group(1) ?? '0';
    final initials = customerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !_honorifics.contains(w.toLowerCase()))
        .map((w) => w[0].toUpperCase())
        .take(3)
        .join();
    final padded = digits.padLeft(4, '0');
    return initials.isEmpty ? padded : '$padded-$initials';
  }

  static const _honorifics = {'mr', 'mr.', 'mrs', 'mrs.', 'ms', 'ms.', 'dr',
      'dr.', 'm/s', 'm/s.'};

  Future<bool> numberExists(String number, {int? excludeId}) async {
    final found = await (_db.select(_db.quotations)
          ..where(
              (q) => q.quotationNumber.lower().equals(number.trim().toLowerCase())))
        .get();
    return found.any((q) => q.id != excludeId);
  }

  Stream<List<QuotationSummary>> watchAll({
    String search = '',
    QuotationStatus? status,
  }) {
    final query = _db.select(_db.quotations)
      ..orderBy([(q) => OrderingTerm.desc(q.quotationDate)]);

    if (search.trim().isNotEmpty) {
      final s = '%${search.trim()}%';
      query.where((q) =>
          q.quotationNumber.like(s) |
          q.projectName.like(s) |
          q.customerName.like(s));
    }
    if (status != null) {
      query.where((q) => q.status.equalsValue(status));
    }

    return query.watch().asyncMap((rows) async {
      final items = await _db.select(_db.quotationItems).get();
      final byQuotation = <int, List<QuotationItem>>{};
      for (final item in items) {
        byQuotation.putIfAbsent(item.quotationId, () => []).add(item);
      }
      return rows.map((q) {
        final qItems = byQuotation[q.id] ?? const <QuotationItem>[];
        final subtotal = qItems.where((i) => !i.isOptional).fold<double>(
            0,
            (sum, i) =>
                sum + i.quantity * i.unitPrice * (1 - i.discount / 100));
        final total =
            subtotal * (1 + q.taxPercent / 100) + q.deliveryCharges;
        return QuotationSummary(
          quotation: q,
          itemCount: qItems.length,
          total: total,
        );
      }).toList();
    });
  }

  Future<QuotationDetails?> getDetails(int id) async {
    final q = await (_db.select(_db.quotations)
          ..where((q) => q.id.equals(id)))
        .getSingleOrNull();
    if (q == null) return null;
    final items = await (_db.select(_db.quotationItems)
          ..where((i) => i.quotationId.equals(id))
          ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)]))
        .get();
    return QuotationDetails(quotation: q, items: items);
  }

  /// Creates or replaces a quotation with its items atomically.
  Future<Result<int>> save({
    int? id,
    required QuotationsCompanion header,
    required List<QuotationItemsCompanion> items,
  }) =>
      guard(() async {
        if (header.quotationNumber.present &&
            await numberExists(header.quotationNumber.value, excludeId: id)) {
          throw Exception(
              'Quotation number "${header.quotationNumber.value}" already exists');
        }
        if (items.isEmpty) {
          throw Exception('Add at least one item to the quotation');
        }
        return _db.transaction(() async {
          int quotationId;
          if (id == null) {
            final inserted =
                await _db.into(_db.quotations).insertReturning(header);
            quotationId = inserted.id;
          } else {
            quotationId = id;
            await (_db.update(_db.quotations)..where((q) => q.id.equals(id)))
                .write(header.copyWith(modifiedAt: Value(DateTime.now())));
            await (_db.delete(_db.quotationItems)
                  ..where((i) => i.quotationId.equals(id)))
                .go();
          }
          var order = 0;
          for (final item in items) {
            await _db.into(_db.quotationItems).insert(item.copyWith(
                  quotationId: Value(quotationId),
                  sortOrder: Value(order++),
                ));
          }
          return quotationId;
        });
      });

  Future<Result<void>> updateStatus(int id, QuotationStatus status) =>
      guard(() async {
        await (_db.update(_db.quotations)..where((q) => q.id.equals(id)))
            .write(QuotationsCompanion(
          status: Value(status),
          modifiedAt: Value(DateTime.now()),
        ));
      });

  Future<Result<void>> delete(int id) => guard(() async {
        await _db.transaction(() async {
          await (_db.delete(_db.quotationItems)
                ..where((i) => i.quotationId.equals(id)))
              .go();
          await (_db.delete(_db.quotations)..where((q) => q.id.equals(id)))
              .go();
        });
      });

  Future<Result<int>> duplicate(int id, String newNumber) => guard(() async {
        final details = await getDetails(id);
        if (details == null) throw Exception('Quotation not found');
        if (await numberExists(newNumber)) {
          throw Exception('Quotation number "$newNumber" already exists');
        }
        final q = details.quotation;
        return _db.transaction(() async {
          final copy =
              await _db.into(_db.quotations).insertReturning(QuotationsCompanion(
                    quotationNumber: Value(newNumber),
                    serialNo:
                        Value(buildSerial(newNumber, q.customerName)),
                    customerName: Value(q.customerName),
                    projectName: Value(q.projectName),
                    salesperson: Value(q.salesperson),
                    quotationDate: Value(DateTime.now()),
                    expiryDate: Value(q.expiryDate),
                    status: Value(QuotationStatus.draft),
                    taxPercent: Value(q.taxPercent),
                    deliveryCharges: Value(q.deliveryCharges),
                    notes: Value(q.notes),
                    terms: Value(q.terms),
                  ));
          for (final item in details.items) {
            await _db
                .into(_db.quotationItems)
                .insert(QuotationItemsCompanion(
                  quotationId: Value(copy.id),
                  productId: Value(item.productId),
                  itemCode: Value(item.itemCode),
                  itemName: Value(item.itemName),
                  category: Value(item.category),
                  description: Value(item.description),
                  imagePath: Value(item.imagePath),
                  quantity: Value(item.quantity),
                  unitPrice: Value(item.unitPrice),
                  discount: Value(item.discount),
                  taxRate: Value(item.taxRate),
                  sortOrder: Value(item.sortOrder),
                  isOptional: Value(item.isOptional),
                ));
          }
          return copy.id;
        });
      });

  Future<int> count() async {
    final c = _db.quotations.id.count();
    final row =
        await (_db.selectOnly(_db.quotations)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }
}
