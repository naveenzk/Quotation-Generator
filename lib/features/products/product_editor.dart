import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/database/app_database.dart';
import '../../shared/widgets/common.dart';

/// Opens the full add/edit product dialog with image gallery management.
Future<void> showProductEditor(BuildContext context, WidgetRef ref,
    {int? productId}) async {
  final details = productId == null
      ? null
      : await ref.read(productRepositoryProvider).getDetails(productId);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 700),
        child: _ProductEditor(existing: details),
      ),
    ),
  );
}

class _ProductEditor extends ConsumerStatefulWidget {
  const _ProductEditor({this.existing});

  final dynamic existing; // ProductDetails?

  @override
  ConsumerState<_ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends ConsumerState<_ProductEditor> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _brand;
  late final TextEditingController _material;
  late final TextEditingController _color;
  late final TextEditingController _dimensions;
  late final TextEditingController _unit;
  late final TextEditingController _warranty;
  late final TextEditingController _costPrice;
  late final TextEditingController _sellingPrice;
  late final TextEditingController _discount;
  late final TextEditingController _taxRate;
  late final TextEditingController _stock;

  int? _categoryId;
  bool _isActive = true;
  bool _saving = false;

  /// Existing stored images still attached.
  late List<ProductImage> _existingImages;

  /// IDs of stored images the user removed.
  final List<int> _removedImageIds = [];

  /// Newly picked (not yet imported) image paths.
  final List<String> _newImagePaths = [];

  Product? get _product => widget.existing?.product;

  @override
  void initState() {
    super.initState();
    final p = _product;
    _code = TextEditingController(text: p?.productCode ?? '');
    _name = TextEditingController(text: p?.name ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _brand = TextEditingController(text: p?.brand ?? '');
    _material = TextEditingController(text: p?.material ?? '');
    _color = TextEditingController(text: p?.color ?? '');
    _dimensions = TextEditingController(text: p?.dimensions ?? '');
    _unit = TextEditingController(text: p?.unit ?? 'pcs');
    _warranty = TextEditingController(text: p?.warranty ?? '');
    _costPrice =
        TextEditingController(text: p == null ? '0' : p.costPrice.toString());
    _sellingPrice = TextEditingController(
        text: p == null ? '' : p.sellingPrice.toString());
    _discount =
        TextEditingController(text: p == null ? '0' : p.discount.toString());
    _taxRate =
        TextEditingController(text: p == null ? '0' : p.taxRate.toString());
    _stock =
        TextEditingController(text: p == null ? '0' : p.stock.toString());
    _categoryId = p?.categoryId;
    _isActive = p?.isActive ?? true;
    _existingImages =
        List<ProductImage>.from(widget.existing?.images ?? const []);
  }

  @override
  void dispose() {
    for (final c in [
      _code, _name, _description, _brand, _material, _color, _dimensions,
      _unit, _warranty, _costPrice, _sellingPrice, _discount, _taxRate, _stock,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      dialogTitle: 'Select product images',
    );
    if (result == null) return;
    setState(() {
      _newImagePaths.addAll(
          result.files.where((f) => f.path != null).map((f) => f.path!));
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      showError(context, 'Select a category');
      return;
    }
    setState(() => _saving = true);

    final data = ProductsCompanion(
      productCode: Value(_code.text.trim()),
      name: Value(_name.text.trim()),
      categoryId: Value(_categoryId!),
      description: Value(_description.text.trim()),
      brand: Value(_brand.text.trim()),
      material: Value(_material.text.trim()),
      color: Value(_color.text.trim()),
      dimensions: Value(_dimensions.text.trim()),
      unit: Value(_unit.text.trim().isEmpty ? 'pcs' : _unit.text.trim()),
      warranty: Value(_warranty.text.trim()),
      costPrice: Value(double.tryParse(_costPrice.text.trim()) ?? 0),
      sellingPrice: Value(double.tryParse(_sellingPrice.text.trim()) ?? 0),
      discount: Value(double.tryParse(_discount.text.trim()) ?? 0),
      taxRate: Value(double.tryParse(_taxRate.text.trim()) ?? 0),
      stock: Value(int.tryParse(_stock.text.trim()) ?? 0),
      isActive: Value(_isActive),
    );

    final repo = ref.read(productRepositoryProvider);
    final result = _product == null
        ? await repo.create(data, _newImagePaths)
        : await repo.update(
            _product!.id,
            data,
            newImagePaths: _newImagePaths,
            removedImageIds: _removedImageIds,
          );

    if (!mounted) return;
    setState(() => _saving = false);
    result.when(
      success: (_) {
        Navigator.of(context).pop();
        showSuccess(context,
            _product == null ? 'Product added' : 'Product updated');
      },
      failure: (msg, [_]) => showError(context, msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(_editorCategoriesProvider);
    final categories = categoriesAsync.value ?? const <Category>[];

    Widget row(List<Widget> children) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: children[i]),
            ],
          ],
        );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                    _product == null ? 'Add Furniture' : 'Edit Furniture',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed:
                    _saving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Divider(height: 24),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  row([
                    TextFormField(
                      controller: _code,
                      decoration: const InputDecoration(
                          labelText: 'Product Code *'),
                      validator: (v) =>
                          Validators.required(v, 'Product code'),
                    ),
                    TextFormField(
                      controller: _name,
                      decoration:
                          const InputDecoration(labelText: 'Name *'),
                      validator: (v) => Validators.required(v, 'Name'),
                    ),
                    DropdownButtonFormField<int>(
                      key: ValueKey(
                          'category_${categories.length}_$_categoryId'),
                      initialValue: _categoryId,
                      decoration:
                          const InputDecoration(labelText: 'Category *'),
                      items: [
                        for (final c in categories)
                          DropdownMenuItem(
                              value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) => setState(() => _categoryId = v),
                      validator: (v) =>
                          v == null ? 'Category is required' : null,
                    ),
                  ]),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      helperText:
                          'One specification per line — shown on the quotation PDF',
                    ),
                    maxLines: 6,
                  ),
                  const SizedBox(height: 12),
                  row([
                    TextFormField(
                      controller: _brand,
                      decoration:
                          const InputDecoration(labelText: 'Brand'),
                    ),
                    TextFormField(
                      controller: _material,
                      decoration:
                          const InputDecoration(labelText: 'Material'),
                    ),
                    TextFormField(
                      controller: _color,
                      decoration:
                          const InputDecoration(labelText: 'Color'),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  row([
                    TextFormField(
                      controller: _dimensions,
                      decoration: const InputDecoration(
                          labelText: 'Dimensions',
                          hintText: 'e.g. 640*680*950-1050'),
                    ),
                    TextFormField(
                      controller: _unit,
                      decoration:
                          const InputDecoration(labelText: 'Unit'),
                    ),
                    TextFormField(
                      controller: _warranty,
                      decoration: const InputDecoration(
                          labelText: 'Warranty',
                          hintText: 'e.g. Warranty 5 Years'),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  row([
                    TextFormField(
                      controller: _costPrice,
                      decoration:
                          const InputDecoration(labelText: 'Cost Price'),
                      validator: (v) => Validators.nonNegativeNumber(v,
                          field: 'Cost price'),
                    ),
                    TextFormField(
                      controller: _sellingPrice,
                      decoration: const InputDecoration(
                          labelText: 'Selling Price *'),
                      validator: (v) => Validators.nonNegativeNumber(v,
                          field: 'Selling price'),
                    ),
                    TextFormField(
                      controller: _discount,
                      decoration: const InputDecoration(
                          labelText: 'Discount %'),
                      validator: (v) =>
                          Validators.percent(v, field: 'Discount'),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  row([
                    TextFormField(
                      controller: _taxRate,
                      decoration: const InputDecoration(
                          labelText: 'GST/VAT %'),
                      validator: (v) =>
                          Validators.percent(v, field: 'GST/VAT'),
                    ),
                    TextFormField(
                      controller: _stock,
                      decoration:
                          const InputDecoration(labelText: 'Stock'),
                      validator: (v) => Validators.nonNegativeNumber(v,
                          field: 'Stock', optional: true),
                    ),
                    SwitchListTile(
                      title: const Text('Active',
                          style: TextStyle(fontSize: 14)),
                      contentPadding: EdgeInsets.zero,
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  const Text('Images',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  _imageGallery(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed:
                    _saving ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imageGallery() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final img in _existingImages)
          _imageThumb(
            child: StoredImage(
                path: img.path,
                width: 96,
                height: 96,
                borderRadius: BorderRadius.circular(8)),
            onRemove: () => setState(() {
              _existingImages.remove(img);
              _removedImageIds.add(img.id);
            }),
          ),
        for (final path in _newImagePaths)
          _imageThumb(
            child: StoredImage(
                path: path,
                width: 96,
                height: 96,
                borderRadius: BorderRadius.circular(8)),
            onRemove: () =>
                setState(() => _newImagePaths.remove(path)),
          ),
        InkWell(
          onTap: _pickImages,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(8),
              color: AppTheme.surfaceGrey,
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_photo_alternate_outlined,
                    color: AppTheme.textSecondary),
                SizedBox(height: 4),
                Text('Add',
                    style: TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageThumb(
      {required Widget child, required VoidCallback onRemove}) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(2),
              child:
                  const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

final _editorCategoriesProvider = FutureProvider<List<Category>>(
    (ref) => ref.watch(categoryRepositoryProvider).getAll());
