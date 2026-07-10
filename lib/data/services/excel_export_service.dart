import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

import '../../core/utils/result.dart';
import '../database/app_database.dart';
import '../repositories/quotation_repository.dart';

/// Exports a quotation to an .xlsx workbook replicating the company's
/// reference workbook (Book1.xlsx) cell-for-cell: meta block in B/C with
/// NTN/STRN at D/E, gold corner bar, logo top-right, bordered column header
/// row, one multi-row block per item with the photo floating over column B,
/// gold "Total Value" bar, disclaimer, twin signature rules and the
/// two-office footer with hyperlinks.
class ExcelExportService {
  final _dateFormat = DateFormat('EEEE, MMMM d, yyyy');
  static const _numFmt = '#,##0';
  static const _gold = '#FFC000';

  // Columns mirror the reference: A S.No | B Item Code (photo) | C Description
  // | D Qty | E Unit price | F Total.
  static const _cSno = 1;
  static const _cCode = 2;
  static const _cDesc = 3;
  static const _cQty = 4;
  static const _cPrice = 5;
  static const _cTotal = 6;

  Future<Result<String>> exportQuotation({
    required QuotationDetails details,
    required CompanyInfo company,
    required String targetPath,
  }) =>
      guard(() async {
        final workbook = xlsio.Workbook();
        final sheet = workbook.worksheets[0];
        sheet.name = _safeSheetName(details.quotation.quotationNumber);

        // Column widths measured from the reference workbook.
        sheet.getRangeByIndex(1, _cSno).columnWidth = 5.18;
        sheet.getRangeByIndex(1, _cCode).columnWidth = 26.27;
        sheet.getRangeByIndex(1, _cDesc).columnWidth = 31.73;
        sheet.getRangeByIndex(1, _cQty).columnWidth = 9.73;
        sheet.getRangeByIndex(1, _cPrice).columnWidth = 14.5;
        sheet.getRangeByIndex(1, _cTotal).columnWidth = 12.54;
        sheet.getRangeByIndex(1, 7).columnWidth = 10;

        // ---- Styles (reference uses Calibri 10 throughout) ----
        xlsio.CellStyle style10({
          bool bold = false,
          String? color,
          String? back,
          bool underline = false,
          xlsio.HAlignType? hAlign,
          String? numberFormat,
          bool wrap = false,
        }) {
          final s = xlsio.CellStyle(workbook)
            ..fontName = 'Calibri'
            ..fontSize = 10
            ..bold = bold;
          if (color != null) s.fontColor = color;
          if (back != null) s.backColor = back;
          if (underline) s.underline = true;
          if (hAlign != null) s.hAlign = hAlign;
          if (numberFormat != null) s.numberFormat = numberFormat;
          if (wrap) s.wrapText = true;
          return s;
        }

        const white = '#FFFFFF';
        final regular = style10();
        final bold = style10(bold: true);
        final boldWrap = style10(bold: true, wrap: true);
        final boldRight = style10(bold: true, hAlign: xlsio.HAlignType.right);
        // Header meta block and disclaimer sit on a white fill in the
        // reference workbook (hides the gridlines behind them).
        final whiteFill = style10(back: white);
        final regularWhite = style10(back: white);
        final boldWhite = style10(bold: true, back: white);
        final labelRightWhite =
            style10(hAlign: xlsio.HAlignType.right, back: white);
        final boldRightWhite =
            style10(bold: true, hAlign: xlsio.HAlignType.right, back: white);
        final num_ = style10(
            hAlign: xlsio.HAlignType.right, numberFormat: _numFmt);
        final redBold = style10(bold: true, color: '#FF0000');
        final blueLink = style10(color: '#0000FF', underline: true);
        final goldFill = style10(back: _gold);
        final goldBoldRight = style10(
            bold: true, back: _gold, hAlign: xlsio.HAlignType.right);
        final goldBoldNum = style10(
            bold: true,
            back: _gold,
            hAlign: xlsio.HAlignType.right,
            numberFormat: _numFmt);
        final header =
            style10(bold: true, back: white, hAlign: xlsio.HAlignType.center)
              ..vAlign = xlsio.VAlignType.center;
        header.borders.bottom.lineStyle = xlsio.LineStyle.thin;
        // Vertical red OPTION marker (rotated cell text, like the PDF's
        // rotated text in the margin).
        final optionStyle = xlsio.CellStyle(workbook)
          ..fontName = 'Calibri'
          ..fontSize = 16
          ..bold = true
          ..fontColor = '#FF0000'
          ..rotation = 90
          ..hAlign = xlsio.HAlignType.center
          ..vAlign = xlsio.VAlignType.center;
        final bottomRule = style10();
        bottomRule.borders.bottom.lineStyle = xlsio.LineStyle.thin;
        final bottomRuleBold = style10(bold: true);
        bottomRuleBold.borders.bottom.lineStyle = xlsio.LineStyle.thin;
        final companyName = xlsio.CellStyle(workbook)
          ..fontName = 'Calibri'
          ..fontSize = 11
          ..bold = true;

        void put(int row, int col, dynamic value, [xlsio.CellStyle? style]) {
          final range = sheet.getRangeByIndex(row, col);
          if (value is num) {
            range.setNumber(value.toDouble());
          } else {
            range.setText(value.toString());
          }
          if (style != null) range.cellStyle = style;
        }

        void putHyperlink(
            int row, int col, String display, String url) {
          final range = sheet.getRangeByIndex(row, col);
          range.setText(display);
          range.cellStyle = blueLink;
          if (url.isNotEmpty) {
            final String target;
            if (url.contains('@')) {
              target = 'mailto:$url';
            } else if (RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(url)) {
              target = url;
            } else {
              target = 'https://$url';
            }
            sheet.hyperlinks
                .add(range, xlsio.HyperlinkType.url, target, display);
          }
        }

        /// Bottom border under a span of cells (the reference's rules and
        /// signature lines are drawn this way).
        void rule(int row, int fromCol, int toCol, [bool boldText = false]) {
          for (var c = fromCol; c <= toCol; c++) {
            final range = sheet.getRangeByIndex(row, c);
            range.cellStyle = boldText ? bottomRuleBold : bottomRule;
          }
        }

        // ---- Meta block (rows 2..7, exactly like the reference) ----
        // The whole block sits on a white fill, like the reference.
        for (var row = 2; row <= 7; row++) {
          for (var c = _cCode; c <= _cTotal; c++) {
            sheet.getRangeByIndex(row, c).cellStyle = whiteFill;
          }
        }
        // Empty values keep their row (the template geometry is fixed) but
        // drop the label, matching the PDF which hides empty meta rows.
        final q = details.quotation;
        void metaRow(int row, String label, String value) {
          if (value.trim().isEmpty) return;
          put(row, _cCode, label, labelRightWhite);
          put(row, _cDesc, value, boldWhite);
        }

        metaRow(2, 'Quotation Ref. No.', q.quotationNumber);
        metaRow(3, 'Project Serial No.', q.serialNo);
        metaRow(4, 'Date:', _dateFormat.format(q.quotationDate));
        metaRow(5, 'Client Name:', q.customerName);
        metaRow(6, 'Project Name:', q.projectName);
        metaRow(7, 'Sales Person:', q.salesperson);
        put(6, _cQty, 'NTN:', boldRightWhite);
        sheet.getRangeByName('E6:F6').merge();
        put(6, _cPrice, company.ntn, boldWhite);
        put(7, _cQty, 'STRN:', boldRightWhite);
        sheet.getRangeByName('E7:F7').merge();
        put(7, _cPrice, company.strn, boldWhite);

        // Gold corner bar (an image in the reference; a gold fill here).
        for (var row = 2; row <= 7; row++) {
          sheet.getRangeByIndex(row, _cSno).cellStyle = goldFill;
        }

        // Logo top-right (~290x85 px in the reference), else company name.
        final logoBytes = await _loadImage(company.logoPath);
        if (logoBytes != null) {
          // Sized so the right edge lands on column F's edge like the
          // reference (the library only anchors at column boundaries).
          final pic = sheet.pictures.addStream(1, _cQty, logoBytes);
          pic.width = 250;
          pic.height = 73;
        } else {
          put(1, _cQty, company.name, companyName);
        }

        // ---- Column header row (row 9): bottom rule only ----
        const headerRow = 9;
        put(headerRow, _cSno, 'S. No.', header);
        put(headerRow, _cCode, 'Item Code', header);
        put(headerRow, _cDesc, 'Description ', header);
        put(headerRow, _cQty, 'Qty ', header);
        put(headerRow, _cPrice, 'Unit price', header);
        put(headerRow, _cTotal, 'Total', header);

        // ---- Item blocks ----
        // Reference block: category line, then S.No/code/qty/price row with
        // the photo floating over column B, description lines below, a blank
        // line before the warranty line, then the bordered "Pictures are
        // indicative" row. Photo spans ~11 rows, so a block is min 13 rows.
        var r = headerRow + 1;
        var sno = 1;
        for (final item in details.items) {
          final blockStart = r;
          final lineTotal = item.quantity * item.unitPrice;

          if (item.category.isNotEmpty) {
            put(r, _cDesc, item.category, boldWrap);
          }
          r++;

          // Main figures row; the photo anchors here over column B.
          put(r, _cSno, sno, regular);
          put(r, _cDesc, item.itemName.isEmpty ? item.itemCode : item.itemName,
              bold);
          if (!item.isOptional) put(r, _cQty, item.quantity, regular);
          put(r, _cPrice, item.unitPrice, num_);
          put(r, _cTotal, item.isOptional ? item.unitPrice : lineTotal, num_);

          final photoBytes = await _loadImage(item.imagePath);
          if (photoBytes != null) {
            final pic = sheet.pictures.addStream(r, _cCode, photoBytes);
            pic.width = 137;
            pic.height = 193;
          }
          r++;

          final lines = item.description
              .split('\n')
              .where((l) => l.trim().isNotEmpty)
              .toList();
          final warrantyIdx = lines.indexWhere(
              (l) => l.trim().toLowerCase().startsWith('warranty'));
          for (var i = 0; i < lines.length; i++) {
            final t = lines[i].trim();
            final lower = t.toLowerCase();
            if (i == warrantyIdx && i > 0) r++; // blank gap, like the ref
            if (lower.startsWith('video link:')) {
              final url = t.substring(t.indexOf(':') + 1).trim();
              putHyperlink(r, _cDesc, 'Video Link: Click Here', url);
            } else if (lower.startsWith('warranty')) {
              put(r, _cDesc, t, redBold);
            } else if (lower.startsWith('size')) {
              put(r, _cDesc, t, bold);
            } else {
              put(r, _cDesc, t, regular);
            }
            r++;
          }

          // Keep the block tall enough for the floating photo (13 rows in
          // the reference) before closing it with the bordered footer row.
          if (r < blockStart + 13) r = blockStart + 13;

          // Vertical OPTION marker standing in the S.No column, like the
          // PDF's rotated margin text (below the item number).
          if (item.isOptional) {
            final marker = sheet.getRangeByIndex(
                blockStart + 2, _cSno, blockStart + 11, _cSno);
            marker.merge();
            marker.setText('OPTION');
            marker.cellStyle = optionStyle;
          }
          rule(r, _cSno, _cTotal);
          put(r, _cCode,
              'Pictures are indicative and for Illustration purpose only',
              bottomRuleBold);
          r++;
          sno++;
        }

        // ---- Totals (plain rows, gold Grand Total bar — like the PDF) ----
        put(r, _cPrice, 'Total Value:', boldRight);
        put(r, _cTotal, details.subtotal, num_);
        r++;
        if (q.taxPercent > 0) {
          put(r, _cPrice, 'GST@ ${_pct(q.taxPercent)}%:', boldRight);
          put(r, _cTotal, details.taxAmount, num_);
          r++;
        }
        if (q.deliveryCharges > 0) {
          put(r, _cPrice, 'Delivery Charges & Installation:', boldRight);
          put(r, _cTotal, q.deliveryCharges, num_);
          r++;
        }
        put(r, _cDesc, '', goldFill);
        put(r, _cQty, '', goldFill);
        put(r, _cPrice, 'Grand Total Value:', goldBoldRight);
        put(r, _cTotal, details.grandTotal, goldBoldNum);
        r++;

        // ---- Disclaimer (column B, 3 blank rows above, like the ref) ----
        r += 3;
        final terms = q.terms.trim();
        final notes = q.notes.trim();
        if (terms.isNotEmpty || notes.isNotEmpty) {
          // The disclaimer sits on a white band like the reference.
          void whiteBand(int row) {
            for (var c = _cCode; c <= _cTotal; c++) {
              sheet.getRangeByIndex(row, c).cellStyle = whiteFill;
            }
          }

          whiteBand(r);
          put(r, _cCode, 'Disclaimer', boldWhite);
          r++;
          for (final line in terms.split('\n')) {
            if (line.trim().isEmpty) continue;
            whiteBand(r);
            put(r, _cCode, line.trim(), regularWhite);
            r++;
          }
          for (final line in notes.split('\n')) {
            if (line.trim().isEmpty) continue;
            whiteBand(r);
            put(r, _cCode, line.trim(), regularWhite);
            r++;
          }
        }

        // ---- Signature rules: A:B and D:F underlines, labels beneath ----
        void signatures(String left, String right) {
          rule(r, _cSno, _cCode);
          rule(r, _cQty, _cTotal);
          r++;
          put(r, _cCode, left, regular);
          put(r, _cPrice, right, regular);
          r++;
        }

        r += 5;
        signatures('Sales Manager', 'Account Manager');
        r += 3;
        signatures('For Client', 'Internal');

        // ---- Footer: rule across, company name, two office columns ----
        r += 3;
        rule(r, _cSno, _cTotal);
        r++;
        put(r, _cCode, company.name, companyName);
        r++;
        put(r, _cCode, company.headOfficeLabel, bold);
        put(r, _cQty, company.branchOfficeLabel, bold);
        r++;
        final hoLines = company.headOfficeAddress
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList();
        final brLines = company.branchOfficeAddress
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList();
        for (var i = 0; i < hoLines.length || i < brLines.length; i++) {
          if (i < hoLines.length) put(r, _cCode, hoLines[i].trim(), regular);
          if (i < brLines.length) put(r, _cQty, brLines[i].trim(), regular);
          r++;
        }
        put(r, _cCode, company.headOfficeTel, regular);
        put(r, _cQty, company.branchOfficeTel, regular);
        r++;
        putHyperlink(r, _cCode, company.website, company.website);
        putHyperlink(r, _cQty, company.email, company.email);

        // Page setup like the reference: portrait, centered horizontally,
        // and scaled to one page wide so the Total column never spills onto
        // its own page when saving/printing to PDF. Height is deliberately
        // left unconstrained (see _forceFitWidthOnly below) so a quotation
        // with many items paginates onto additional A4 pages instead of
        // being squeezed to fit on a single page, matching pdf_service.dart.
        sheet.pageSetup
          ..paperSize = xlsio.ExcelPaperSize.paperA4
          ..orientation = xlsio.ExcelPageOrientation.portrait
          ..isCenterHorizontally = true
          ..isFitToPage = true
          ..fitToPagesWide = 1
          ..fitToPagesTall = 0
          ..leftMargin = 0.25
          ..rightMargin = 0.25
          ..topMargin = 0.5
          ..bottomMargin = 0.5;

        final rawBytes = workbook.saveAsStream();
        workbook.dispose();
        final bytes = _forceFitWidthOnly(rawBytes);
        final out = targetPath.toLowerCase().endsWith('.xlsx')
            ? targetPath
            : '$targetPath.xlsx';
        await File(out).writeAsBytes(bytes);
        return out;
      });

  /// Syncfusion XlsIO has no public way to express Excel's "Fit to: 1 page(s)
  /// wide by (blank) tall" — its `fitToPagesTall` setter rejects 0 and forces
  /// 1, and the writer only emits `fitToWidth`/`fitToHeight` when the value is
  /// greater than 1. The net effect is that the workbook it saves has no
  /// `<pageSetup>` element at all, so Excel/PDF converters fall back to the
  /// OOXML default of fitting to exactly one page both wide AND tall,
  /// shrinking a multi-item quotation down to an unreadable sliver on a
  /// single page instead of paginating like pdf_service.dart does.
  ///
  /// This patches the generated sheet XML directly so it carries an explicit
  /// `fitToWidth="1" fitToHeight="0"` — the literal convention Excel itself
  /// writes when a user leaves "tall" blank in the Page Setup dialog, telling
  /// Excel and PDF converters to scale only for width and let the content
  /// flow onto as many pages tall as it needs.
  Uint8List _forceFitWidthOnly(List<int> xlsxBytes) {
    final archive = ZipDecoder().decodeBytes(xlsxBytes);
    ArchiveFile? sheetFile;
    for (final f in archive.files) {
      if (f.name == 'xl/worksheets/sheet1.xml') {
        sheetFile = f;
        break;
      }
    }
    if (sheetFile == null) return Uint8List.fromList(xlsxBytes);
    var xml = utf8.decode(sheetFile.content as List<int>);

    const pageSetupTag =
        '<pageSetup paperSize="9" orientation="portrait" '
        'fitToWidth="1" fitToHeight="0"/>';
    if (xml.contains('<pageSetup')) {
      xml = xml.replaceFirst(
        RegExp(r'<pageSetup[^>]*/>'),
        pageSetupTag,
      );
    } else {
      // Insert right before <headerFooter, which is where the schema
      // requires <pageSetup> to sit (after <pageMargins>, before
      // <headerFooter>).
      xml = xml.replaceFirst('<headerFooter', '$pageSetupTag<headerFooter');
    }

    final newContent = utf8.encode(xml);
    final newArchive = Archive();
    for (final f in archive.files) {
      if (f.name == 'xl/worksheets/sheet1.xml') {
        newArchive.addFile(
          ArchiveFile(f.name, newContent.length, newContent),
        );
      } else if (f.isFile) {
        newArchive.addFile(
          ArchiveFile(f.name, f.size, f.content as List<int>),
        );
      }
    }
    final encoded = ZipEncoder().encode(newArchive);
    if (encoded == null) return Uint8List.fromList(xlsxBytes);
    return Uint8List.fromList(encoded);
  }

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
