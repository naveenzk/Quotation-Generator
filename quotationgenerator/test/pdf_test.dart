import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quotation_generator/data/database/app_database.dart';
import 'package:quotation_generator/data/repositories/quotation_repository.dart';
import 'package:quotation_generator/data/services/pdf_service.dart';

/// Generates a quotation PDF replicating the KARWI965 reference document
/// and verifies the output. The file is written to build/test_output/ so it
/// can be inspected manually.
void main() {
  test('PDF generation matches reference structure', () async {
    final customer = Customer(
      id: 1,
      companyName: '',
      customerName: 'Mr. Umer Javed',
      phone: '',
      email: '',
      address: '',
      city: 'Karachi',
      country: 'Pakistan',
      ntn: '',
      gstNumber: '',
      notes: '',
      createdAt: DateTime(2026, 3, 9),
    );

    final quotation = Quotation(
      id: 1,
      quotationNumber: 'KARWI965',
      serialNo: QuotationRepository.buildSerial('KARWI965', 'Mr. Umer Javed'),
      customerId: 1,
      projectName: 'Seating',
      salesperson: 'Sales Team',
      quotationDate: DateTime(2026, 3, 9),
      expiryDate: null,
      status: QuotationStatus.draft,
      taxPercent: 25,
      deliveryCharges: 12000,
      notes: '',
      terms: 'Payment Terms: 100% Advance with the order.\n'
          'All prices quoted are ex-Karachi.\n'
          'Delivery within 5-6 Working Days.',
      createdAt: DateTime(2026, 3, 9),
      modifiedAt: DateTime(2026, 3, 9),
    );

    QuotationItem item({
      required int id,
      required String code,
      required String description,
      required double qty,
      required double price,
      bool optional = false,
    }) =>
        QuotationItem(
          id: id,
          quotationId: 1,
          productId: id,
          itemCode: code,
          itemName: code,
          category: 'Mesh Chair',
          description: description,
          imagePath: '',
          quantity: qty,
          unitPrice: price,
          discount: 0,
          taxRate: 0,
          sortOrder: id - 1,
          isOptional: optional,
        );

    final items = [
      item(
        id: 1,
        code: 'Star - B',
        qty: 4,
        price: 24000,
        description: 'Medium back with Mesh Cover\n'
            'Fixed Lumbar support\n'
            'High density foam\n'
            'Fixed arms\n'
            'Normal mechanism with one position locking\n'
            'Black (Gas lift)\n'
            'Black PP (Frame finish)\n'
            'Nylon (Base finish) and Black PU castors\n'
            'Warranty 5 Years\n'
            'Size: 640*680*950-1050',
      ),
      item(
        id: 2,
        code: 'Star - C',
        qty: 1,
        price: 22400,
        optional: true,
        description: 'Medium back with Mesh Cover\n'
            'Sled Base\n'
            'Fixed lumbar support\n'
            'High density foam\n'
            'Black PP (Frame finish)\n'
            'Black (Base finish) with armrest\n'
            'Warranty 5 Years\n'
            'Size: 640*680*960',
      ),
      item(
        id: 3,
        code: 'Merry - A',
        qty: 1,
        price: 56000,
        optional: true,
        description: 'High back chair\n'
            'Back: Invisible adjustable lumbar support\n'
            'Arm: 4D adjustable armrest with PU covered\n'
            'Foam: Good quality molded foam(PU)\n'
            'Mechanism: 4 lock weight-sensitive synchro tilt mechanism,\n'
            'tension auto adjust.\n'
            'Seat slide function(adjustable seat depth)\n'
            'Gas lift: 100mm extended length, Class-3 gas lift\n'
            'Video Link: Click Here\n'
            'Warranty 5 Years\n'
            'Size: 630*565*1130-1230H',
      ),
    ];

    // Use the real bundled images so the visual output matches production.
    String img(String name) {
      final f = File('assets/seed/images/$name');
      return f.existsSync() ? f.absolute.path : '';
    }

    final withImages = [
      items[0].copyWith(imagePath: img('star_-_b.jpg')),
      items[1].copyWith(imagePath: img('star_-_c.png')),
      items[2].copyWith(imagePath: img('merry_-_a.png')),
    ];

    final details = QuotationDetails(
      quotation: quotation,
      customer: customer,
      items: withImages,
    );

    // Reference math: 4 x 24,000 = 96,000; GST 25% = 24,000;
    // delivery = 12,000; grand total = 132,000.
    expect(details.subtotal, 96000);
    expect(details.taxAmount, 24000);
    expect(details.grandTotal, 132000);
    expect(quotation.serialNo, '0965-UJ');

    final logoFile = File('assets/seed/images/company_logo.png');
    final company = CompanyInfo(
      id: 1,
      name: 'Workplace Inspirations',
      logoPath: logoFile.existsSync() ? logoFile.absolute.path : '',
      phone: '',
      email: 'info@workplaceinspirations.com',
      website: 'www.workplaceinspirations.com',
      headOfficeLabel: 'Karachi Head Office',
      headOfficeAddress:
          'Suite 301, Plot 4-C, Main Khayaban e Ittehad,\nPhase 7, DHA, Karachi',
      headOfficeTel: 'Tel: +92 21 35893946, +92 21 35893947',
      branchOfficeLabel: 'Lahore Office',
      branchOfficeAddress:
          '2nd Floor, Building # 57, CCA,\nPhase 6, DHA, Lahore',
      branchOfficeTel: 'Tel: +92 42 32173391, +92 42 32172171',
      ntn: '5060989-1',
      strn: '3277876157255',
    );

    final bytes = await PdfService().buildQuotationPdf(
      details: details,
      company: company,
    );

    expect(bytes.length, greaterThan(1000));
    // %PDF magic header
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');

    final outDir = Directory('build/test_output');
    outDir.createSync(recursive: true);
    File('${outDir.path}/KARWI965_test.pdf').writeAsBytesSync(bytes);
  });
}
