import 'package:flutter_test/flutter_test.dart';
import 'package:quotation_generator/core/utils/validators.dart';
import 'package:quotation_generator/data/repositories/quotation_repository.dart';

void main() {
  group('Validators', () {
    test('required rejects empty values', () {
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('  '), isNotNull);
      expect(Validators.required('ok'), isNull);
    });

    test('email validates format', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email(''), isNull); // optional by default
    });

    test('percent enforces 0-100', () {
      expect(Validators.percent('150'), isNotNull);
      expect(Validators.percent('-5'), isNotNull);
      expect(Validators.percent('25'), isNull);
    });
  });

  group('Quotation serial', () {
    test('builds serial from number and customer initials', () {
      expect(QuotationRepository.buildSerial('KARWI965', 'Mr. Umer Javed'),
          '0965-UJ');
      expect(QuotationRepository.buildSerial('KARWI12', 'Alice'), '0012-A');
      expect(QuotationRepository.buildSerial('KARWI7', ''), '0007');
    });
  });
}
