import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import '../../core/utils/result.dart';
import '../database/app_database.dart';
import '../repositories/quotation_repository.dart';

/// Exports a quotation to an .xlsx workbook shaped like the company's
/// original Excel quotation format (meta block, item rows with
/// specification lines, totals with gold grand-total row, disclaimer,
/// signatures and office footer).
class ExcelExportService {
  static final _gold = ExcelColor.fromHexString('#FFC000');
  static final _red = ExcelColor.fromHexString('#FF0000');
  static final _blue = ExcelColor.fromHexString('#0000FF');

  final _dateFormat = DateFormat('EEEE, MMMM d, yyyy');

  Future<Result<String>> exportQuotation({
    required QuotationDetails details,
    required CompanyInfo company,
    required String targetPath,
  }) =>
      guard(() async {
        final excel = Excel.createExcel();
        final sheet = excel[details.quotation.quotationNumber];
        excel.setDefaultSheet(details.quotation.quotationNumber);
        excel.delete('Sheet1');

        // Column widths approximating the reference layout.
        sheet.setColumnWidth(0, 8); // S. No.
        sheet.setColumnWidth(1, 22); // Item Code
        sheet.setColumnWidth(2, 52); // Description
        sheet.setColumnWidth(3, 7); // Qty
        sheet.setColumnWidth(4, 13); // Unit price
        sheet.setColumnWidth(5, 13); // Total

        final bold = CellStyle(bold: true);
        final boldRight =
            CellStyle(bold: true, horizontalAlign: HorizontalAlign.Right);
        final right = CellStyle(horizontalAlign: HorizontalAlign.Right);
        final redBold = CellStyle(bold: true, fontColorHex: _red);
        final blueBold = CellStyle(
            bold: true, fontColorHex: _blue, underline: Underline.Single);
        final goldBold = CellStyle(
            bold: true,
            backgroundColorHex: _gold,
            horizontalAlign: HorizontalAlign.Right);

        var r = 0;

        void put(int row, int col, dynamic value, [CellStyle? style]) {
          final cell = sheet.cell(
              CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
          if (value is num) {
            cell.value = DoubleCellValue(value.toDouble());
          } else {
            cell.value = TextCellValue(value.toString());
          }
          if (style != null) cell.cellStyle = style;
        }

        // ---- Header meta block ----
        final q = details.quotation;
        put(r, 1, 'Quotation Ref. No.', right);
        put(r, 2, q.quotationNumber, bold);
        r++;
        put(r, 1, 'Project Serial No.', right);
        put(r, 2, q.serialNo, bold);
        r++;
        put(r, 1, 'Date:', right);
        put(r, 2, _dateFormat.format(q.quotationDate), bold);
        r++;
        put(r, 1, 'Client Name:', right);
        put(r, 2, details.customer.customerName, bold);
        r++;
        put(r, 1, 'Project Name:', right);
        put(r, 2, q.projectName, bold);
        put(r, 4, 'NTN:', bold);
        put(r, 5, company.ntn, bold);
        r++;
        put(r, 1, 'Sales Person:', right);
        put(r, 2, q.salesperson, bold);
        put(r, 4, 'STRN:', bold);
        put(r, 5, company.strn, bold);
        r += 2;

        // ---- Items table ----
        put(r, 0, 'S. No.', bold);
        put(r, 1, 'Item Code', bold);
        put(r, 2, 'Description', bold);
        put(r, 3, 'Qty', bold);
        put(r, 4, 'Unit price', bold);
        put(r, 5, 'Total', bold);
        r++;

        var sno = 1;
        for (final item in details.items) {
          final lineTotal =
              item.quantity * item.unitPrice * (1 - item.discount / 100);

          if (item.category.isNotEmpty) {
            put(r, 2, item.category, bold);
            r++;
          }
          put(r, 0, sno);
          if (item.isOptional) put(r, 1, 'OPTION', redBold);
          put(r, 2, item.itemCode, bold);
          if (!item.isOptional) {
            put(r, 3, item.quantity, right);
          }
          put(r, 4, item.unitPrice, right);
          if (item.isOptional) {
            put(r, 5, '-', right);
          } else {
            put(r, 5, lineTotal, right);
          }
          r++;

          for (final line in item.description.split('\n')) {
            final t = line.trim();
            if (t.isEmpty) continue;
            final lower = t.toLowerCase();
            final style = lower.startsWith('warranty')
                ? redBold
                : lower.startsWith('size')
                    ? bold
                    : lower.startsWith('video link')
                        ? blueBold
                        : null;
            put(r, 2, t, style);
            r++;
          }
          put(r, 1, 'Pictures are indicative and for Illustration purpose only',
              bold);
          r += 2;
          sno++;
        }

        // ---- Totals ----
        put(r, 4, 'Total Value:', boldRight);
        put(r, 5, details.subtotal, right);
        r++;
        if (q.taxPercent > 0) {
          put(r, 4, 'GST@ ${_pct(q.taxPercent)}%:', boldRight);
          put(r, 5, details.taxAmount, right);
          r++;
        }
        if (q.deliveryCharges > 0) {
          put(r, 4, 'Delivery Charges & Installation:', boldRight);
          put(r, 5, q.deliveryCharges, right);
          r++;
        }
        put(r, 4, 'Grand Total Value:', goldBold);
        put(r, 5, details.grandTotal, goldBold);
        r += 2;

        // ---- Disclaimer ----
        if (q.terms.trim().isNotEmpty) {
          put(r, 1, 'Disclaimer', bold);
          r++;
          for (final line in q.terms.split('\n')) {
            if (line.trim().isEmpty) continue;
            put(r, 1, line.trim());
            r++;
          }
          r++;
        }

        // ---- Signatures ----
        put(r, 1, 'Sales Manager', bold);
        put(r, 4, 'Account Manager', bold);
        r++;
        put(r, 1, 'For Client');
        put(r, 4, 'Internal');
        r += 2;

        // ---- Footer ----
        put(r, 1, company.name, bold);
        r++;
        put(r, 1, company.headOfficeLabel, bold);
        put(r, 4, company.branchOfficeLabel, bold);
        r++;
        final hoLines = company.headOfficeAddress.split('\n');
        final brLines = company.branchOfficeAddress.split('\n');
        for (var i = 0; i < hoLines.length || i < brLines.length; i++) {
          if (i < hoLines.length) put(r, 1, hoLines[i].trim());
          if (i < brLines.length) put(r, 4, brLines[i].trim());
          r++;
        }
        put(r, 1, company.headOfficeTel);
        put(r, 4, company.branchOfficeTel);
        r++;
        put(r, 1, company.website, blueBold);
        put(r, 4, company.email, blueBold);

        final bytes = excel.save();
        if (bytes == null) throw Exception('Failed to encode workbook');
        final out = targetPath.toLowerCase().endsWith('.xlsx')
            ? targetPath
            : '$targetPath.xlsx';
        await File(out).writeAsBytes(bytes);
        return out;
      });

  String _pct(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
