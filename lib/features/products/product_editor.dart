import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/product_repository.dart';
import '../../shared/widgets/common.dart';
import 'image_transform_editor.dart';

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
        constraints:
            dialogConstraints(context, maxWidth: 680, maxHeight: 640),
        child: _ProductEditor(existing: details),
      ),
    ),
  );
}

class _ProductEditor extends ConsumerStatefulWidget {
  const _ProductEditor({this.existing});

  final ProductDetails? existing;

  @override
  ConsumerState<_ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends ConsumerState<_ProductEditor> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _dimensions;
  late final TextEditingController _videoLink;
  late final TextEditingController _warranty;
  late final TextEditingController _sellingPrice;

  int? _categoryId;
  bool _saving = false;

  /// Existing stored images still attached.
  late List<ProductImage> _existingImages;

  /// IDs of stored images the user removed.
  final List<int> _removedImageIds = [];

  /// Newly picked (not yet imported) image paths.
  final List<String> _newImagePaths = [];

  /// Framing set for a newly picked image (keyed by its source path) —
  /// held in memory since the image has no database row to attach it to
  /// until the product itself is saved.
  final Map<String, ImageTransform> _newImageTransforms = {};

  Product? get _product => widget.existing?.product;

  static String _trimZero(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void initState() {
    super.initState();
    final p = _product;
    _code = TextEditingController(text: p?.productCode ?? '');
    _name = TextEditingController(text: p?.name ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _dimensions = TextEditingController(text: p?.dimensions ?? '');
    _videoLink = TextEditingController(text: p?.videoLink ?? '');
    _warranty = TextEditingController(text: p?.warranty ?? '');
    _sellingPrice = TextEditingController(
        text: p == null ? '' : _trimZero(p.sellingPrice));
    _categoryId = p?.categoryId;
    _existingImages =
        List<ProductImage>.from(widget.existing?.images ?? const []);
  }

  @override
  void dispose() {
    for (final c in [
      _code, _name, _description, _dimensions, _videoLink, _warranty,
      _sellingPrice,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// A product only ever shows one photo on the quotation (PDF/Excel use
  /// the first image), so the editor only keeps one — picking a new photo
  /// replaces whatever image (stored or newly picked) was there before.
  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      dialogTitle: 'Select product image',
    );
    final path = result?.files.firstOrNull?.path;
    if (path == null || !mounted) return;
    setState(() {
      _removedImageIds.addAll(_existingImages.map((i) => i.id));
      _existingImages.clear();
      _newImagePaths.clear();
      _newImageTransforms.clear();
      _newImagePaths.add(path);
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
      dimensions: Value(_dimensions.text.trim()),
      videoLink: Value(_videoLink.text.trim()),
      warranty: Value(_warranty.text.trim()),
      sellingPrice: Value(double.tryParse(_sellingPrice.text.trim()) ?? 0),
    );

    final repo = ref.read(productRepositoryProvider);
    final result = _product == null
        ? await repo.create(data, _newImagePaths,
            imageTransforms: _newImageTransforms)
        : await repo.update(
            _product!.id,
            data,
            newImagePaths: _newImagePaths,
            removedImageIds: _removedImageIds,
            newImageTransforms: _newImageTransforms,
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

  Future<void> _editTransform(ProductImage img) async {
    final current = ImageTransform(
      offsetX: img.offsetX,
      offsetY: img.offsetY,
      scaleX: img.scaleX,
      scaleY: img.scaleY,
    );
    final categories = ref.read(_editorCategoriesProvider).value ?? const [];
    final matches = categories.where((c) => c.id == _categoryId);
    final categoryName = matches.isEmpty ? '' : matches.first.name;
    final result = await showImageTransformEditor(
      context,
      imagePath: img.path,
      initial: current,
      itemCode: _code.text.trim(),
      categoryName: categoryName,
      description: _description.text.trim(),
      warranty: _warranty.text.trim(),
      dimensions: _dimensions.text.trim(),
      unitPrice: double.tryParse(_sellingPrice.text.trim()) ?? 0,
    );
    if (result == null || !mounted) return;

    // Commits directly — the image is already a saved row, and framing is
    // cosmetic (unlike the rest of this form's price/description fields),
    // so it shouldn't need the outer Save button too. Waiting for that was
    // an easy step to miss, since the split-screen preview already looks
    // finished right after Apply.
    await ref.read(productRepositoryProvider).setImageTransform(
          img.id,
          offsetX: result.offsetX,
          offsetY: result.offsetY,
          scaleX: result.scaleX,
          scaleY: result.scaleY,
        );
    if (!mounted) return;
    setState(() {
      final i = _existingImages.indexWhere((e) => e.id == img.id);
      if (i != -1) {
        _existingImages[i] = _existingImages[i].copyWith(
          offsetX: Value(result.offsetX),
          offsetY: Value(result.offsetY),
          scaleX: Value(result.scaleX),
          scaleY: Value(result.scaleY),
        );
      }
    });
    showSuccess(context, 'Photo framing saved');
  }

  Future<void> _editNewTransform(String path) async {
    final categories = ref.read(_editorCategoriesProvider).value ?? const [];
    final matches = categories.where((c) => c.id == _categoryId);
    final categoryName = matches.isEmpty ? '' : matches.first.name;
    final result = await showImageTransformEditor(
      context,
      imagePath: path,
      initial: _newImageTransforms[path] ?? const ImageTransform(),
      itemCode: _code.text.trim(),
      categoryName: categoryName,
      description: _description.text.trim(),
      warranty: _warranty.text.trim(),
      dimensions: _dimensions.text.trim(),
      unitPrice: double.tryParse(_sellingPrice.text.trim()) ?? 0,
    );
    // Not saved to the database yet — held until the product itself is
    // saved, since this image doesn't have a row to attach it to.
    if (result != null && mounted) {
      setState(() => _newImageTransforms[path] = result);
    }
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
          padding: const EdgeInsets.fromLTRB(20, 14, 10, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                    _product == null ? 'Add Furniture' : 'Edit Furniture',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed:
                    _saving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Divider(height: 16),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _description,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      helperText:
                          'One specification per line — shown on the quotation PDF',
                    ),
                    maxLines: 6,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _videoLink,
                    decoration: const InputDecoration(
                      labelText: 'Video Link',
                      hintText: 'https://…',
                      helperText: 'Shown on the quotation as a clickable '
                          '"Video Link: Click Here"',
                    ),
                    keyboardType: TextInputType.url,
                    validator: (v) => Validators.url(v),
                  ),
                  const SizedBox(height: 10),
                  row([
                    TextFormField(
                      controller: _dimensions,
                      decoration: const InputDecoration(
                          labelText: 'Dimensions',
                          hintText: 'e.g. 640*680*950-1050'),
                    ),
                    TextFormField(
                      controller: _warranty,
                      decoration: const InputDecoration(
                          labelText: 'Warranty',
                          hintText: 'e.g. 5 Years'),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _sellingPrice,
                    decoration:
                        const InputDecoration(labelText: 'Selling Price *'),
                    validator: (v) =>
                        Validators.nonNegativeNumber(v, field: 'Selling price'),
                  ),
                  const SizedBox(height: 14),
                  const Text('Image',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  _imageGallery(),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed:
                    _saving ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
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
    if (_existingImages.isNotEmpty) {
      final img = _existingImages.first;
      return _imageThumb(
        child: StoredImage(
            path: img.path,
            width: 76,
            height: 76,
            borderRadius: BorderRadius.circular(8)),
        onRemove: () => setState(() {
          _existingImages.remove(img);
          _removedImageIds.add(img.id);
        }),
        onEdit: () => _editTransform(img),
      );
    }
    if (_newImagePaths.isNotEmpty) {
      final path = _newImagePaths.first;
      return _imageThumb(
        child: StoredImage(
            path: path,
            width: 76,
            height: 76,
            borderRadius: BorderRadius.circular(8)),
        onRemove: () => setState(() {
          _newImagePaths.remove(path);
          _newImageTransforms.remove(path);
        }),
        onEdit: () => _editNewTransform(path),
      );
    }
    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(8),
      child: Builder(builder: (context) {
        final colors = AppColors.of(context);
        return Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(8),
            color: colors.surface,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_outlined,
                  size: 20, color: colors.textSecondary),
              const SizedBox(height: 3),
              Text('Add',
                  style: TextStyle(
                      fontSize: 11, color: colors.textSecondary)),
            ],
          ),
        );
      }),
    );
  }

  Widget _imageThumb({
    required Widget child,
    required VoidCallback onRemove,
    VoidCallback? onEdit,
  }) {
    return Stack(
      children: [
        if (onEdit != null)
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(8),
            child: child,
          )
        else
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
        if (onEdit != null)
          Positioned(
            bottom: 2,
            left: 2,
            child: InkWell(
              onTap: onEdit,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(2),
                child: const Icon(Icons.crop, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}

final _editorCategoriesProvider = FutureProvider<List<Category>>(
    (ref) => ref.watch(categoryRepositoryProvider).getAll());
