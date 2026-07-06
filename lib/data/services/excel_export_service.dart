import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

import '../../core/utils/result.dart';
import '../database/app_database.dart';
import '../repositories/quotation_repository.dart';

/// Exports a quotation to an .xlsx workbook laid out exactly like
/// [PdfService]'s printed quotation — same column structure, item photos,
/// company logo, gold grand-total row, disclaimer, signatures and office
/// footer — so the Excel and PDF outputs are visually equivalent.
class ExcelExportService {
  final _dateFormat = DateFormat('EEEE, MMMM d, yyyy');
  static const _numFmt = '#,##0';

  // Columns: 1 S.No | 2 Photo | 3 Description | 4 Qty | 5 Unit price | 6 Total
  static const _cSno = 1;
  static const _cPhoto = 2;
  static const _cDesc = 3;
  static const _cQty = 4;
  static const _cPrice = 5;
  static const _cTotal = 6;
  static const _cLogo = 7;

  Future<Result<String>> exportQuotation({
    required QuotationDetails details,
    required CompanyInfo company,
    required String targetPath,
  }) =>
      guard(() async {
        final workbook = xlsio.Workbook();
        final sheet = workbook.worksheets[0];
        sheet.name = _safeSheetName(details.quotation.quotationNumber);

        sheet.getRangeByIndex(1, _cSno).columnWidth = 6;
        sheet.getRangeByIndex(1, _cPhoto).columnWidth = 14;
        sheet.getRangeByIndex(1, _cDesc).columnWidth = 52;
        sheet.getRangeByIndex(1, _cQty).columnWidth = 7;
        sheet.getRangeByIndex(1, _cPrice).columnWidth = 13;
        sheet.getRangeByIndex(1, _cTotal).columnWidth = 13;
        sheet.getRangeByIndex(1, _cLogo).columnWidth = 20;

        final bold = xlsio.CellStyle(workbook)..bold = true;
        final boldRight = xlsio.CellStyle(workbook)
          ..bold = true
          ..hAlign = xlsio.HAlignType.right;
        final right = xlsio.CellStyle(workbook)
          ..hAlign = xlsio.HAlignType.right;
        final rightNum = xlsio.CellStyle(workbook)
          ..hAlign = xlsio.HAlignType.right
          ..numberFormat = _numFmt;
        final centerNum = xlsio.CellStyle(workbook)
          ..hAlign = xlsio.HAlignType.center
          ..numberFormat = '#,##0.##';
        final redBold = xlsio.CellStyle(workbook)
          ..bold = true
          ..fontColor = '#FF0000';
        final blueBold = xlsio.CellStyle(workbook)
          ..bold = true
          ..fontColor = '#0000FF'
          ..underline = true;
        final goldBoldRight = xlsio.CellStyle(workbook)
          ..bold = true
          ..backColor = '#FFC000'
          ..hAlign = xlsio.HAlignType.right;
        final goldBoldRightNum = xlsio.CellStyle(workbook)
          ..bold = true
          ..backColor = '#FFC000'
          ..hAlign = xlsio.HAlignType.right
          ..numberFormat = _numFmt;
        final headerRule = xlsio.CellStyle(workbook)..bold = true;
        headerRule.borders.top.lineStyle = xlsio.LineStyle.thin;
        headerRule.borders.bottom.lineStyle = xlsio.LineStyle.thin;
        final rowRule = xlsio.CellStyle(workbook);
        rowRule.borders.bottom.lineStyle = xlsio.LineStyle.thin;

        var r = 1;

        void put(int row, int col, dynamic value, [xlsio.CellStyle? style]) {
          final range = sheet.getRangeByIndex(row, col);
          if (value is num) {
            range.setNumber(value.toDouble());
          } else {
            range.setText(value.toString());
          }
          if (style != null) range.cellStyle = style;
        }

        void putHyperlink(int row, int col, String display, String url,
            xlsio.CellStyle style) {
          final range = sheet.getRangeByIndex(row, col);
          range.setText(display);
          range.cellStyle = style;
          sheet.hyperlinks.add(range, xlsio.HyperlinkType.url, url, display);
        }

        // ---- Header meta block ----
        final q = details.quotation;
        put(r, _cPhoto, 'Quotation Ref. No.', right);
        put(r, _cDesc, q.quotationNumber, bold);
        r++;
        put(r, _cPhoto, 'Project Serial No.', right);
        put(r, _cDesc, q.serialNo, bold);
        r++;
        put(r, _cPhoto, 'Date:', right);
        put(r, _cDesc, _dateFormat.format(q.quotationDate), bold);
        r++;
        put(r, _cPhoto, 'Client Name:', right);
        put(r, _cDesc, q.customerName, bold);
        r++;
        put(r, _cPhoto, 'Project Name:', right);
        put(r, _cDesc, q.projectName, bold);
        put(r, _cPrice, 'NTN:', bold);
        put(r, _cTotal, company.ntn, bold);
        r++;
        put(r, _cPhoto, 'Sales Person:', right);
        put(r, _cDesc, q.salesperson, bold);
        put(r, _cPrice, 'STRN:', bold);
        put(r, _cTotal, company.strn, bold);
        r++;

        final logoBytes = await _loadImage(company.logoPath);
        if (logoBytes != null) {
          final pic = sheet.pictures.addStream(1, _cLogo, logoBytes);
          pic.width = 150;
          pic.height = 46;
        } else {
          put(1, _cLogo, company.name, bold);
        }

        r += 2;

        // ---- Items table ----
        put(r, _cSno, 'S. No.', headerRule);
        put(r, _cPhoto, 'Item Code', headerRule);
        put(r, _cDesc, 'Description', headerRule);
        put(r, _cQty, 'Qty', headerRule);
        put(r, _cPrice, 'Unit price', headerRule);
        put(r, _cTotal, 'Total', headerRule);
        r++;

        var sno = 1;
        for (final item in details.items) {
          final lineTotal =
              item.quantity * item.unitPrice * (1 - item.discount / 100);

          if (item.isOptional) {
            put(r, _cSno, 'OPTION', redBold);
            r++;
          }
          if (item.category.isNotEmpty) {
            put(r, _cDesc, item.category, bold);
            r++;
          }

          final photoBytes = await _loadImage(item.imagePath);
          if (photoBytes != null) {
            final pic = sheet.pictures.addStream(r, _cPhoto, photoBytes);
            pic.width = 90;
            pic.height = 110;
          }
          sheet.getRangeByIndex(r, _cPhoto).rowHeight = 82;

          put(r, _cSno, sno);
          put(r, _cDesc, item.itemCode, bold);
          if (!item.isOptional) {
            put(r, _cQty, item.quantity, centerNum);
          }
          put(r, _cPrice, item.unitPrice, rightNum);
          put(
              r,
              _cTotal,
              item.isOptional ? item.unitPrice : lineTotal,
              rightNum);
          r++;

          for (final line in item.description.split('\n')) {
            final t = line.trim();
            if (t.isEmpty) continue;
            final lower = t.toLowerCase();
            if (lower.startsWith('video link:')) {
              final url = t.substring(t.indexOf(':') + 1).trim();
              putHyperlink(r, _cDesc, 'Video Link: Click Here', url, blueBold);
            } else {
              final style = lower.startsWith('warranty')
                  ? redBold
                  : lower.startsWith('size')
                      ? bold
                      : null;
              put(r, _cDesc, t, style);
            }
            r++;
          }
          put(r, _cPhoto, 'Pictures are indicative and for Illustration '
              'purpose only', bold);
          r += 2;
          sno++;
        }

        // ---- Totals ----
        put(r, _cPrice, 'Total Value:', boldRight);
        put(r, _cTotal, details.subtotal, rightNum);
        r++;
        if (q.taxPercent > 0) {
          put(r, _cPrice, 'GST@ ${_pct(q.taxPercent)}%:', boldRight);
          put(r, _cTotal, details.taxAmount, rightNum);
          r++;
        }
        if (q.deliveryCharges > 0) {
          put(r, _cPrice, 'Delivery Charges & Installation:', boldRight);
          put(r, _cTotal, q.deliveryCharges, rightNum);
          r++;
        }
        put(r, _cPrice, 'Grand Total Value:', goldBoldRight);
        put(r, _cTotal, details.grandTotal, goldBoldRightNum);
        r += 2;

        // ---- Disclaimer ----
        if (q.terms.trim().isNotEmpty) {
          put(r, _cPhoto, 'Disclaimer', bold);
          r++;
          for (final line in q.terms.split('\n')) {
            if (line.trim().isEmpty) continue;
            put(r, _cPhoto, line.trim());
            r++;
          }
          r++;
        }

        // ---- Signatures ----
        put(r, _cPhoto, 'Sales Manager', bold);
        put(r, _cPrice, 'Account Manager', bold);
        r++;
        put(r, _cPhoto, 'For Client');
        put(r, _cPrice, 'Internal');
        r += 2;

        // ---- Footer ----
        put(r, _cPhoto, company.name, bold);
        r++;
        put(r, _cPhoto, company.headOfficeLabel, bold);
        put(r, _cPrice, company.branchOfficeLabel, bold);
        r++;
        final hoLines = company.headOfficeAddress.split('\n');
        final brLines = company.branchOfficeAddress.split('\n');
        for (var i = 0; i < hoLines.length || i < brLines.length; i++) {
          if (i < hoLines.length) put(r, _cPhoto, hoLines[i].trim());
          if (i < brLines.length) put(r, _cPrice, brLines[i].trim());
          r++;
        }
        put(r, _cPhoto, company.headOfficeTel);
        put(r, _cPrice, company.branchOfficeTel);
        r++;
        put(r, _cPhoto, company.website, blueBold);
        put(r, _cPrice, company.email, blueBold);

        final bytes = workbook.saveAsStream();
        workbook.dispose();
        final out = targetPath.toLowerCase().endsWith('.xlsx')
            ? targetPath
            : '$targetPath.xlsx';
        await File(out).writeAsBytes(bytes);
        return out;
      });

  Future<Uint8List?> _loadImage(String path) async {
    if (path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    try {
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  /// Excel sheet names can't contain \ / ? * [ ] : and are capped at 31 chars.
  String _safeSheetName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[\\/?*\[\]:]'), '-');
    return cleaned.length > 31 ? cleaned.substring(0, 31) : cleaned;
  }

  String _pct(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
