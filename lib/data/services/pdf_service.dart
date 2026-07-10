import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vector_math/vector_math_64.dart' show Matrix4;

import '../database/app_database.dart';
import '../repositories/quotation_repository.dart';

/// Generates quotation PDFs replicating the company's reference document
/// (KARWI series, originally produced from Excel) — Letter page, Calibri,
/// gold #FFC000 accents, borderless item table with horizontal rules,
/// red rotated OPTION marker for optional items.
class PdfService {
  // Exact colors measured from the reference PDF.
  static const PdfColor _gold = PdfColor.fromInt(0xFFFFC000);
  static const PdfColor _red = PdfColor.fromInt(0xFFFF0000);
  static const PdfColor _blue = PdfColor.fromInt(0xFF0000FF);
  static const PdfColor _black = PdfColors.black;

  // Reference layout metrics (points, Letter 612x792).
  static const double _marginLeft = 20;
  static const double _marginRight = 20.7;
  static const double _fontSize = 9.1;
  static const double _lineHeight = 11.05;

  // Column boundaries measured from the reference:
  // S.No 20..45 | Item Code 45..184 | Description 184..423
  // Qty 423..448.5 | Unit price 448.5..530 | Total 530..591.3
  static const double _wSno = 25;
  static const double _wCode = 139;
  static const double _wDesc = 239.3;
  static const double _wQty = 25.5;
  static const double _wPrice = 81.5;
  static const double _wTotal = 61.3;

  // A page fits 4 items, so an exact multiple of this always fills the
  // last item page completely.
  static const int _itemsPerPage = 4;

  final _dateFormat = DateFormat('EEEE, MMMM d, yyyy');
  final _amount = NumberFormat('#,##0', 'en_US');

  Future<Uint8List> buildQuotationPdf({
    required QuotationDetails details,
    required CompanyInfo company,
    String currency = 'Rs',
  }) async {
    final doc = pw.Document(
      title: details.quotation.quotationNumber,
      author: company.name,
    );

    final logo = await _loadImage(company.logoPath);
    final itemImages = <int, pw.MemoryImage>{};
    for (final item in details.items) {
      final img = await _loadImage(item.imagePath);
      if (img != null) itemImages[item.id] = img;
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: const PdfPageFormat(
          612,
          792,
          marginLeft: _marginLeft,
          marginRight: _marginRight,
          marginTop: 20,
          marginBottom: 28,
        ),
        theme: await _theme(),
        header: (context) => _pageHeader(details, company, logo),
        build: (context) => [
          ..._itemBlocks(details, itemImages),
          // With more than one item, keep the totals/disclaimer/signatures/
          // footer block together on its own fresh page rather than letting
          // it trail awkwardly after wherever the last item lands — unless
          // the last item page only has a single leftover item on it (e.g.
          // 5 or 9 items with 4 per page), in which case there's plenty of
          // room and the footer joins that item instead.
          if (details.items.length > 1 &&
              details.items.length % _itemsPerPage != 1)
            pw.NewPage(),
          pw.SizedBox(height: 8),
          _totals(details),
          pw.SizedBox(height: 44),
          _disclaimer(details),
          pw.SizedBox(height: 56),
          _signatureRow('Sales Manager', 'Account Manager'),
          pw.SizedBox(height: 60),
          _signatureRow('For Client', 'Internal'),
          pw.SizedBox(height: 48),
          _companyFooter(company),
        ],
      ),
    );

    return doc.save();
  }

  /// Calibri (the reference was produced in Excel) with Helvetica fallback.
  Future<pw.ThemeData> _theme() async {
    pw.Font? load(String file) {
      try {
        final f = File('C:\\Windows\\Fonts\\$file');
        if (f.existsSync()) {
          return pw.Font.ttf(f.readAsBytesSync().buffer.asByteData());
        }
      } catch (_) {
        // Fall through to the built-in font.
      }
      return null;
    }

    final base = load('calibri.ttf') ?? load('arial.ttf');
    final bold = load('calibrib.ttf') ?? load('arialbd.ttf');
    final italic = load('calibrii.ttf') ?? load('ariali.ttf');
    return pw.ThemeData.withFont(
      base: base ?? pw.Font.helvetica(),
      bold: bold ?? pw.Font.helveticaBold(),
      italic: italic ?? pw.Font.helveticaOblique(),
    );
  }

  Future<pw.MemoryImage?> _loadImage(String path) async {
    if (path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    try {
      return pw.MemoryImage(await file.readAsBytes());
    } catch (_) {
      return null;
    }
  }

  pw.TextStyle get _regular =>
      const pw.TextStyle(fontSize: _fontSize, lineSpacing: 1.4);
  pw.TextStyle get _bold => pw.TextStyle(
      fontSize: _fontSize,
      fontWeight: pw.FontWeight.bold,
      lineSpacing: 1.4);

  // ---------------------------------------------------------------- header

  /// Gold corner bar + meta block + logo + NTN/STRN + column header row.
  /// Repeats on every page, exactly like the reference.
  pw.Widget _pageHeader(
      QuotationDetails d, CompanyInfo company, pw.MemoryImage? logo) {
    final q = d.quotation;

    pw.Widget? metaRow(String label, String value) {
      if (value.trim().isEmpty) return null;
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 1.6),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 142,
              child: pw.Text(label, style: _regular,
                  textAlign: pw.TextAlign.right),
            ),
            pw.SizedBox(width: 4),
            pw.Expanded(child: pw.Text(value, style: _bold)),
          ],
        ),
      );
    }

    pw.Widget taxRow(String label, String value) {
      return pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 30,
            child: pw.Text(label, style: _bold),
          ),
          pw.Text(value, style: _bold),
        ],
      );
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Gold corner bar (22.4 x 68.5 pt in the reference).
            pw.Container(
              width: 22.4,
              height: 68.5,
              margin: const pw.EdgeInsets.only(top: 7.7),
              color: _gold,
            ),
            pw.SizedBox(width: 26),
            // Meta block.
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.only(top: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    metaRow('Quotation Ref. No.', q.quotationNumber),
                    metaRow('Project Serial No.', q.serialNo),
                    metaRow('Date:', _dateFormat.format(q.quotationDate)),
                    metaRow('Client Name:', q.customerName),
                    metaRow('Project Name:', q.projectName),
                  ].whereType<pw.Widget>().toList(),
                ),
              ),
            ),
            // Logo + NTN/STRN.
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logo != null)
                  pw.Container(
                    width: 188,
                    height: 54,
                    alignment: pw.Alignment.centerRight,
                    child: pw.Image(logo, fit: pw.BoxFit.contain),
                  )
                else
                  pw.Container(
                    width: 188,
                    height: 54,
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(company.name,
                        style: pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold)),
                  ),
                pw.SizedBox(height: 8),
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 33),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      taxRow('NTN:', company.ntn),
                      pw.SizedBox(height: 1.5),
                      taxRow('STRN:', company.strn),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        _columnHeaderRow(),
      ],
    );
  }

  /// "S. No. | Item Code | Description | Qty | Unit price | Total" with a
  /// rule below only.
  pw.Widget _columnHeaderRow() {
    return pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(width: 0.75, color: _black),
        ),
      ),
      padding: const pw.EdgeInsets.symmetric(vertical: 2.4),
      child: pw.Row(
        children: [
          pw.SizedBox(
              width: _wSno,
              child: pw.Text('S. No.', style: _bold)),
          pw.SizedBox(
              width: _wCode,
              child: pw.Text('Item Code',
                  style: _bold, textAlign: pw.TextAlign.center)),
          pw.SizedBox(
              width: _wDesc,
              child: pw.Text('Description',
                  style: _bold, textAlign: pw.TextAlign.center)),
          pw.SizedBox(
              width: _wQty,
              child: pw.Text('Qty', style: _bold,
                  textAlign: pw.TextAlign.center)),
          pw.SizedBox(
              width: _wPrice,
              child: pw.Text('Unit price',
                  style: _bold, textAlign: pw.TextAlign.center)),
          pw.SizedBox(
              width: _wTotal,
              child: pw.Text('Total',
                  style: _bold, textAlign: pw.TextAlign.center)),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- item blocks

  List<pw.Widget> _itemBlocks(
      QuotationDetails d, Map<int, pw.MemoryImage> itemImages) {
    final blocks = <pw.Widget>[];
    for (var i = 0; i < d.items.length; i++) {
      blocks.add(_itemBlock(d.items[i], i + 1, itemImages[d.items[i].id]));
    }
    return blocks;
  }

  /// Renders one description line with reference styling:
  /// warranty lines red bold, size lines bold, video links a clickable
  /// blue underlined "Video Link: Click Here".
  pw.Widget _descLine(String line) {
    final trimmed = line.trim();
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('video link:')) {
      final url = trimmed.substring(trimmed.indexOf(':') + 1).trim();
      final style = pw.TextStyle(
          fontSize: _fontSize - 0.9,
          fontWeight: pw.FontWeight.bold,
          color: _blue,
          decoration: pw.TextDecoration.underline);
      return pw.UrlLink(
        destination: url,
        child: pw.Text('Video Link: Click Here', style: style),
      );
    }
    pw.TextStyle style = _regular;
    if (lower.startsWith('warranty')) {
      style = pw.TextStyle(
          fontSize: _fontSize,
          fontWeight: pw.FontWeight.bold,
          color: _red);
    } else if (lower.startsWith('size')) {
      style = _bold;
    }
    return pw.Text(trimmed, style: style);
  }

  pw.Widget _itemBlock(QuotationItem item, int sno, pw.MemoryImage? image) {
    final lineTotal = item.quantity * item.unitPrice;

    final allLines = item.description
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();

    // The reference leaves a blank gap before the warranty line.
    final warrantyIdx =
        allLines.indexWhere((l) => l.trim().toLowerCase().startsWith('warranty'));

    // Small gap under every description line — slightly airier than the
    // reference's solid text block.
    pw.Widget spaced(pw.Widget child) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 1.4), child: child);

    final descChildren = <pw.Widget>[
      if (item.category.isNotEmpty)
        spaced(pw.Text(item.category, style: _bold)),
      spaced(pw.Text(
          item.itemName.isEmpty ? item.itemCode : item.itemName,
          style: _bold)),
      for (var i = 0; i < allLines.length; i++) ...[
        if (i == warrantyIdx && i > 0) pw.SizedBox(height: _lineHeight),
        spaced(_descLine(allLines[i])),
      ],
    ];

    return pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(
            bottom: pw.BorderSide(width: 0.75, color: _black)),
      ),
      padding: const pw.EdgeInsets.only(top: 8, bottom: 1),
      child: pw.Stack(
        children: [
          // Rotated red OPTION marker in the left margin (drawn as an
          // overlay: rotateBox must not be width-constrained, so it sits
          // unpositioned in the Stack and is offset with padding).
          if (item.isOptional)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 36),
              child: pw.Transform.rotateBox(
                angle: 1.5708, // 90° counter-clockwise, reads bottom-up
                child: pw.Text(
                  'OPTION',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: _red,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // S. No. column.
              pw.SizedBox(
                width: _wSno,
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 10, top: 11),
                  child: pw.Text('$sno', style: _regular),
                ),
              ),
              // Item Code column holds the product photo.
              pw.SizedBox(
                width: _wCode,
                child: image != null
                    ? pw.Container(
                        alignment: pw.Alignment.topCenter,
                        padding: const pw.EdgeInsets.only(top: 6),
                        child: pw.SizedBox(
                          width: 98,
                          height: 124,
                          child: pw.ClipRect(
                            // Image's own layout box shrinks to its
                            // contain-fit content size (not the full 98x124
                            // slot) — without this Align forcing ClipRect's
                            // box back to the full slot, zooming/panning
                            // clips against the wrong (smaller) rectangle,
                            // cutting the photo's top and bottom.
                            child: pw.Align(
                              alignment: pw.Alignment.topCenter,
                              child: pw.Transform(
                                transform: Matrix4.identity()
                                  ..translateByDouble(
                                    item.imageOffsetX ?? 0,
                                    // PDF space has Y increasing upward, but
                                    // the editor's offsetY follows Flutter's
                                    // screen convention (Y down) — flip sign
                                    // so "drag down" pans down in both.
                                    -(item.imageOffsetY ?? 0),
                                    0,
                                    1,
                                  )
                                  ..scaleByDouble(
                                    item.imageScaleX ?? 1,
                                    item.imageScaleY ?? 1,
                                    1,
                                    1,
                                  ),
                                alignment: pw.Alignment.center,
                                child:
                                    pw.Image(image, fit: pw.BoxFit.contain),
                              ),
                            ),
                          ),
                        ),
                      )
                    : pw.SizedBox(height: 4),
              ),
              // Description.
              pw.SizedBox(
                width: _wDesc,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: descChildren,
                ),
              ),
              // Qty — blank for optional items.
              pw.SizedBox(
                width: _wQty,
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 11),
                  child: pw.Text(
                    item.isOptional ? '' : _qty(item.quantity),
                    style: _regular,
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              ),
              // Unit price.
              pw.SizedBox(
                width: _wPrice,
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 11, right: 5),
                  child: pw.Text(
                    _amount.format(item.unitPrice),
                    style: _regular,
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ),
              // Total — just the unit price for optional items.
              pw.SizedBox(
                width: _wTotal,
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 11),
                  child: pw.Text(
                    item.isOptional
                        ? _amount.format(item.unitPrice)
                        : _amount.format(lineTotal),
                    style: _regular,
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ),
            ],
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 27, top: 2),
            child: pw.Text(
                'Pictures are indicative and for Illustration purpose only',
                style: _bold),
          ),
            ],
          ),
        ],
      ),
    );
  }

  String _qty(double qty) =>
      qty == qty.roundToDouble() ? qty.toInt().toString() : qty.toString();

  String _pct(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  // ---------------------------------------------------------------- totals

  pw.Widget _totals(QuotationDetails d) {
    final q = d.quotation;

    // Label column right-aligned, ending at the Description/Qty boundary
    // (x=423), values right-aligned at the right margin — like the reference.
    pw.Widget row(String label, String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 0.6),
        child: pw.Row(
          children: [
            pw.SizedBox(
              width: _wSno + _wCode + _wDesc,
              child:
                  pw.Text(label, style: _bold, textAlign: pw.TextAlign.right),
            ),
            pw.Expanded(
              child: pw.Text(value,
                  style: _regular, textAlign: pw.TextAlign.right),
            ),
          ],
        ),
      );
    }

    return pw.Column(
      children: [
        row('Total Value:', _amount.format(d.subtotal)),
        if (q.taxPercent > 0)
          row('GST@ ${_pct(q.taxPercent)}%:', _amount.format(d.taxAmount)),
        if (q.deliveryCharges > 0)
          row('Delivery Charges & Installation:',
              _amount.format(q.deliveryCharges)),
        // Gold grand total bar spanning from the Item Code column to the
        // right edge (x=184..591 in the reference). Label and value columns
        // mirror the plain totals rows so everything lines up.
        pw.Row(
          children: [
            pw.SizedBox(width: _wSno + _wCode),
            pw.Expanded(
              child: pw.Container(
                color: _gold,
                padding: const pw.EdgeInsets.symmetric(vertical: 1.2),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: _wDesc,
                      child: pw.Text('Grand Total Value:',
                          style: _bold, textAlign: pw.TextAlign.right),
                    ),
                    pw.Expanded(
                      child: pw.Text(_amount.format(d.grandTotal),
                          style: _bold, textAlign: pw.TextAlign.right),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------ disclaimer

  pw.Widget _disclaimer(QuotationDetails d) {
    final terms = d.quotation.terms.trim();
    final notes = d.quotation.notes.trim();
    if (terms.isEmpty && notes.isEmpty) return pw.SizedBox();

    return pw.Padding(
      padding: const pw.EdgeInsets.only(left: 27),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Disclaimer', style: _bold),
          ...terms
              .split('\n')
              .where((l) => l.trim().isNotEmpty)
              .map((l) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 0.6),
                    child: pw.Text(l.trim(), style: _regular),
                  )),
          if (notes.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            ...notes
                .split('\n')
                .where((l) => l.trim().isNotEmpty)
                .map((l) => pw.Text(l.trim(), style: _regular)),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------ signatures

  pw.Widget _signatureRow(String left, String right) {
    pw.Widget block(String label) {
      return pw.Column(
        children: [
          pw.Container(width: 210, height: 0.9, color: _black),
          pw.SizedBox(height: 2.5),
          pw.Text(label, style: _regular),
        ],
      );
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 27),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [block(left), block(right)],
      ),
    );
  }

  // ---------------------------------------------------------------- footer

  pw.Widget _companyFooter(CompanyInfo company) {
    pw.Widget link(String text) => pw.Text(text,
        style: pw.TextStyle(
            fontSize: _fontSize,
            color: _blue,
            decoration: pw.TextDecoration.underline));

    pw.Widget office(String label, String address, String tel,
        String linkText) {
      return pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label, style: _bold),
            ...address
                .split('\n')
                .where((l) => l.trim().isNotEmpty)
                .map((l) => pw.Text(l.trim(), style: _regular)),
            pw.Text(tel, style: _regular),
            if (linkText.isNotEmpty) link(linkText),
          ],
        ),
      );
    }

    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 4, left: 27, right: 5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(width: 1.4, color: _black)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(company.name,
              style: pw.TextStyle(
                  fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 2),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              office(company.headOfficeLabel, company.headOfficeAddress,
                  company.headOfficeTel, company.website),
              pw.SizedBox(width: 30),
              office(company.branchOfficeLabel, company.branchOfficeAddress,
                  company.branchOfficeTel, company.email),
            ],
          ),
        ],
      ),
    );
  }
}
