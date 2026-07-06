import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quotationgenerator/data/database/app_database.dart';

void main() {
  test('v2 -> v3 migration on copied real database', () async {
    final path = 'test_migration_copy.sqlite';
    final db =
        AppDatabase.forTesting(NativeDatabase(File(path), logStatements: true));
    final quotations = await db.select(db.quotations).get();
    // ignore: avoid_print
    print('OK — migrated successfully. Quotations: ${quotations.length}');
    for (final q in quotations) {
      // ignore: avoid_print
      print('  #${q.id} ${q.quotationNumber} customerName="${q.customerName}"');
    }
    await db.close();
  });
}
