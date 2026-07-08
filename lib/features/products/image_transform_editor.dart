import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';

/// PDF photo-box framing for one product image (pan/zoom/stretch). Null
/// fields mean "default framing" — contain-fit, centered, matching the
/// original look before this editor existed.
class ImageTransform {
  const ImageTransform({this.offsetX, this.offsetY, this.scaleX, this.scaleY});

  final double? offsetX;
  final double? offsetY;
  final double? scaleX;
  final double? scaleY;
}

/// Opens the pan/zoom/stretch editor for a product image. The preview
/// mirrors the actual quotation row — S.No, the 98x124pt photo box, and the
/// category/code/description/warranty block — using the exact column
/// widths from PdfService._itemBlock (pdf_service.dart), so this is a true
/// WYSIWYG preview of the PDF, not just an isolated image crop tool.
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
        constraints: dialogConstraints(context, maxWidth: 660, maxHeight: 620),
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
  // Exact photo-box + column metrics from pdf_service.dart's _itemBlock, so
  // this preview row is the same shape as the printed one (1pt = 1px here).
  static const double _photoWidth = 98;
  static const double _photoHeight = 124;
  static const double _wSno = 25;
  static const double _wCode = 139;
  static const double _wDesc = 239.3;
  static const double _wQty = 25.5;
  static const double _wPrice = 81.5;
  static const double _wTotal = 61.3;
  static const double _lineHeight = 11.05;

  static const double _maxOffset = 60;
  static const double _minScale = 0.4;
  static const double _maxScale = 4.0;

  final _scrollResolver = PointerSignalResolver();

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
  }

  void _reset() {
    setState(() {
      _offsetX = 0;
      _offsetY = 0;
      _scaleX = 1;
      _scaleY = 1;
    });
  }

  void _pan(Offset delta) {
    setState(() {
      _offsetX = (_offsetX + delta.dx).clamp(-_maxOffset, _maxOffset);
      _offsetY = (_offsetY + delta.dy).clamp(-_maxOffset, _maxOffset);
    });
  }

  void _zoom(double factor) {
    setState(() {
      _scaleX = (_scaleX * factor).clamp(_minScale, _maxScale);
      _scaleY = (_scaleY * factor).clamp(_minScale, _maxScale);
    });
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Drag the photo to reposition, scroll to zoom. This row '
                  'is shown exactly as it prints on the quotation.',
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
                const SizedBox(height: 14),
                _quotationRowPreview(colors),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 27, top: 2),
                  child: Text('Pictures are indicative and for '
                      'Illustration purpose only',
                      style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: colors.textSecondary)),
                ),
                const SizedBox(height: 18),
                _stretchSlider('Diagonal', _diagonalValue, _setDiagonal),
                const Divider(height: 20),
                _stretchSlider(
                    'Width', _scaleX, (v) => setState(() => _scaleX = v)),
                _stretchSlider(
                    'Height', _scaleY, (v) => setState(() => _scaleY = v)),
                const SizedBox(height: 6),
              ],
            ),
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

  Widget _quotationRowPreview(AppColors colors) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(width: 0.75, color: colors.text)),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: _wSno,
            child: Padding(
              padding: EdgeInsets.only(left: 10, top: 11),
              child: Text('1.', style: TextStyle(fontSize: 9)),
            ),
          ),
          SizedBox(
            width: _wCode,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                  alignment: Alignment.topCenter, child: _photoBox(colors)),
            ),
          ),
          SizedBox(width: _wDesc, child: _descriptionBlock()),
          SizedBox(
            width: _wQty,
            child: const Padding(
              padding: EdgeInsets.only(top: 11),
              child: Text('1',
                  style: TextStyle(fontSize: 9), textAlign: TextAlign.center),
            ),
          ),
          SizedBox(
            width: _wPrice,
            child: Padding(
              padding: const EdgeInsets.only(top: 11, right: 5),
              child: Text(Formatters.amount(widget.unitPrice),
                  style: const TextStyle(fontSize: 9),
                  textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: _wTotal,
            child: Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(Formatters.amount(widget.unitPrice),
                  style: const TextStyle(fontSize: 9),
                  textAlign: TextAlign.right),
            ),
          ),
        ],
      ),
    );
  }

  Widget _descriptionBlock() {
    final lines = widget.description
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    final warrantyIdx = lines.indexWhere(
        (l) => l.trim().toLowerCase().startsWith('warranty'));
    const style = TextStyle(fontSize: 9);
    const bold = TextStyle(fontSize: 9, fontWeight: FontWeight.bold);
    Widget spaced(Widget child) =>
        Padding(padding: const EdgeInsets.only(bottom: 1.4), child: child);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.categoryName.isNotEmpty)
          spaced(Text(widget.categoryName, style: bold)),
        spaced(Text(widget.itemCode, style: bold)),
        for (var i = 0; i < lines.length; i++) ...[
          if (i == warrantyIdx && i > 0) const SizedBox(height: _lineHeight),
          spaced(Text(lines[i], style: style)),
        ],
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
