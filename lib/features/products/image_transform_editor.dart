import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/product_repository.dart' show ImageTransform;
import '../../data/repositories/quotation_repository.dart';
import '../../data/services/pdf_service.dart';

/// Opens the pan/zoom/stretch editor for a product image. The right-hand
/// side renders the actual PDF (via PdfService, the same code path used for
/// real quotations) so there's no chance of the preview drifting out of
/// sync with what prints — a hand-built Flutter mockup of the PDF layout
/// was tried first and proved fragile (see pdf_service.dart history).
///
/// Returns the edited [ImageTransform], or null if the user cancelled.
Future<ImageTransform?> showImageTransformEditor(
  BuildContext context, {
  required String imagePath,
  required ImageTransform initial,
  required String itemCode,
  required String categoryName,
  required String description,
  required String warranty,
  required String dimensions,
  required double unitPrice,
}) {
  return showDialog<ImageTransform>(
    context: context,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints:
            dialogConstraints(context, maxWidth: 1000, maxHeight: 720),
        child: _ImageTransformEditor(
          imagePath: imagePath,
          initial: initial,
          itemCode: itemCode,
          categoryName: categoryName,
          description: description,
          warranty: warranty,
          dimensions: dimensions,
          unitPrice: unitPrice,
        ),
      ),
    ),
  );
}

class _ImageTransformEditor extends StatefulWidget {
  const _ImageTransformEditor({
    required this.imagePath,
    required this.initial,
    required this.itemCode,
    required this.categoryName,
    required this.description,
    required this.warranty,
    required this.dimensions,
    required this.unitPrice,
  });

  final String imagePath;
  final ImageTransform initial;
  final String itemCode;
  final String categoryName;
  final String description;
  final String warranty;
  final String dimensions;
  final double unitPrice;

  @override
  State<_ImageTransformEditor> createState() => _ImageTransformEditorState();
}

class _ImageTransformEditorState extends State<_ImageTransformEditor> {
  // Matches the PDF's fixed photo box (pdf_service.dart _itemBlock: 98x124
  // pt) — just used here as the drag/zoom input surface's aspect ratio.
  static const double _photoWidth = 98;
  static const double _photoHeight = 124;

  static const double _maxOffset = 60;
  static const double _minScale = 0.4;
  static const double _maxScale = 2.0;

  final _scrollResolver = PointerSignalResolver();
  Timer? _debounce;
  late LayoutCallback _pdfBuild;

  late double _offsetX;
  late double _offsetY;
  late double _scaleX;
  late double _scaleY;

  @override
  void initState() {
    super.initState();
    _offsetX = widget.initial.offsetX ?? 0;
    _offsetY = widget.initial.offsetY ?? 0;
    _scaleX = widget.initial.scaleX ?? 1;
    _scaleY = widget.initial.scaleY ?? 1;
    _pdfBuild = _buildPreviewPdf;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Regenerating the real PDF on every drag/slider tick would be janky —
  /// debounce so it only re-renders shortly after the user pauses.
  void _scheduleRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _pdfBuild = _buildPreviewPdf);
    });
  }

  void _refreshNow() {
    _debounce?.cancel();
    setState(() => _pdfBuild = _buildPreviewPdf);
  }

  Future<Uint8List> _buildPreviewPdf(PdfPageFormat format) {
    final company = CompanyInfo(
      id: 1,
      name: '',
      logoPath: '',
      phone: '',
      email: '',
      website: '',
      headOfficeLabel: '',
      headOfficeAddress: '',
      headOfficeTel: '',
      branchOfficeLabel: '',
      branchOfficeAddress: '',
      branchOfficeTel: '',
      ntn: '',
      strn: '',
    );
    final now = DateTime.now();
    final quotation = Quotation(
      id: 1,
      quotationNumber: 'PREVIEW',
      serialNo: '',
      customerName: '',
      projectName: '',
      salesperson: '',
      quotationDate: now,
      taxPercent: 0,
      deliveryCharges: 0,
      notes: '',
      terms: '',
      createdAt: now,
      modifiedAt: now,
    );
    final item = QuotationItem(
      id: 1,
      quotationId: 1,
      productId: null,
      itemCode: widget.itemCode,
      itemName: widget.itemCode,
      category: widget.categoryName,
      description: Formatters.combineDescription(
        description: widget.description,
        warranty: widget.warranty,
        dimensions: widget.dimensions,
      ),
      imagePath: widget.imagePath,
      quantity: 1,
      unitPrice: widget.unitPrice,
      taxRate: 0,
      sortOrder: 0,
      isOptional: false,
      imageOffsetX: _offsetX == 0 ? null : _offsetX,
      imageOffsetY: _offsetY == 0 ? null : _offsetY,
      imageScaleX: _scaleX == 1 ? null : _scaleX,
      imageScaleY: _scaleY == 1 ? null : _scaleY,
    );
    final details =
        QuotationDetails(quotation: quotation, items: [item]);
    return PdfService().buildQuotationPdf(details: details, company: company);
  }

  void _reset() {
    setState(() {
      _offsetX = 0;
      _offsetY = 0;
      _scaleX = 1;
      _scaleY = 1;
    });
    _refreshNow();
  }

  void _pan(Offset delta) {
    setState(() {
      _offsetX = (_offsetX + delta.dx).clamp(-_maxOffset, _maxOffset);
      _offsetY = (_offsetY + delta.dy).clamp(-_maxOffset, _maxOffset);
    });
    _scheduleRefresh();
  }

  void _zoom(double factor) {
    setState(() {
      _scaleX = (_scaleX * factor).clamp(_minScale, _maxScale);
      _scaleY = (_scaleY * factor).clamp(_minScale, _maxScale);
    });
    _scheduleRefresh();
  }

  /// Representative uniform scale for the "Diagonal" slider — moving it
  /// zooms width and height together, preserving whatever stretch ratio
  /// the Width/Height sliders already set.
  double get _diagonalValue => math.sqrt(_scaleX * _scaleY);

  void _setDiagonal(double value) {
    final current = _diagonalValue;
    if (current <= 0) return;
    _zoom(value / current);
  }

  void _setScaleX(double v) {
    setState(() => _scaleX = v);
    _scheduleRefresh();
  }

  void _setScaleY(double v) {
    setState(() => _scaleY = v);
    _scheduleRefresh();
  }

  void _apply() {
    Navigator.of(context).pop(ImageTransform(
      offsetX: _offsetX == 0 ? null : _offsetX,
      offsetY: _offsetY == 0 ? null : _offsetY,
      scaleX: _scaleX == 1 ? null : _scaleX,
      scaleY: _scaleY == 1 ? null : _scaleY,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 10, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text('Frame Photo',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Divider(height: 16),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 300, child: _controlsPanel(colors)),
              VerticalDivider(width: 1, color: colors.border),
              Expanded(
                child: PdfPreview(
                  key: ValueKey(_pdfBuild),
                  build: _pdfBuild,
                  useActions: false,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  allowPrinting: false,
                  allowSharing: false,
                  scrollViewDecoration: BoxDecoration(color: colors.surface),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
          child: Row(
            children: [
              TextButton(onPressed: _reset, child: const Text('Reset')),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 10),
              FilledButton(onPressed: _apply, child: const Text('Apply')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _controlsPanel(AppColors colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Drag the photo to reposition, scroll to zoom. The right side '
            'is the actual PDF — updates a moment after you stop adjusting.',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 14),
          Center(child: _photoBox(colors)),
          const SizedBox(height: 20),
          _stretchSlider('Diagonal', _diagonalValue, _setDiagonal),
          const Divider(height: 20),
          _stretchSlider('Width', _scaleX, _setScaleX),
          _stretchSlider('Height', _scaleY, _setScaleY),
        ],
      ),
    );
  }

  Widget _stretchSlider(
      String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 68,
          child: Text(label,
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible),
        ),
        Expanded(
          child: Slider(
            min: _minScale,
            max: _maxScale,
            value: value.clamp(_minScale, _maxScale),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 42,
          child: Text('${(value * 100).round()}%',
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.right),
        ),
      ],
    );
  }

  Widget _photoBox(AppColors colors) {
    return Container(
      width: _photoWidth,
      height: _photoHeight,
      decoration: BoxDecoration(border: Border.all(color: colors.border)),
      child: ClipRect(
        child: MouseRegion(
          cursor: SystemMouseCursors.move,
          child: Listener(
            onPointerSignal: (event) {
              if (event is PointerScrollEvent) {
                final dy = event.scrollDelta.dy;
                _scrollResolver.register(event, (_) {
                  _zoom(dy < 0 ? 1.05 : 1 / 1.05);
                });
              }
            },
            child: GestureDetector(
              onPanUpdate: (d) => _pan(d.delta),
              child: Container(
                color: colors.surface,
                alignment: Alignment.center,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..translateByDouble(_offsetX, _offsetY, 0, 1)
                    ..scaleByDouble(_scaleX, _scaleY, 1, 1),
                  child: Image.file(
                    File(widget.imagePath),
                    width: _photoWidth,
                    height: _photoHeight,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
