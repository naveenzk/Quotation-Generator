import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/quotation_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../shared/widgets/common.dart';

/// One editable line in the builder.
class BuilderItem {
  BuilderItem({
    this.productId,
    required this.itemCode,
    required this.itemName,
    required this.category,
    required this.description,
    required this.imagePath,
    this.quantity = 1,
    this.unitPrice = 0,
    this.taxRate = 0,
    this.isOptional = false,
    this.imageOffsetX,
    this.imageOffsetY,
    this.imageScaleX,
    this.imageScaleY,
  });

  int? productId;
  String itemCode;
  String itemName;
  String category;
  String description;
  String imagePath;
  double quantity;
  double unitPrice;
  double taxRate;
  bool isOptional;

  /// PDF photo-box framing, snapshotted from the product image when this
  /// item was added — see the QuotationItems table comment for why.
  double? imageOffsetX;
  double? imageOffsetY;
  double? imageScaleX;
  double? imageScaleY;

  double get lineTotal => quantity * unitPrice;

  factory BuilderItem.fromProduct(ProductDetails details) {
    final p = details.product;
    final primaryImage = details.primaryImageRow;
    return BuilderItem(
      productId: p.id,
      itemCode: p.productCode,
      itemName: p.name,
      category: details.categoryName,
      description: Formatters.combineDescription(
        description: p.description,
        warranty: p.warranty,
        dimensions: p.dimensions,
      ),
      imagePath: primaryImage?.path ?? '',
      quantity: 1,
      unitPrice: p.sellingPrice,
      taxRate: p.taxRate,
      imageOffsetX: primaryImage?.offsetX,
      imageOffsetY: primaryImage?.offsetY,
      imageScaleX: primaryImage?.scaleX,
      imageScaleY: primaryImage?.scaleY,
    );
  }

  factory BuilderItem.fromRow(QuotationItem row) => BuilderItem(
        productId: row.productId,
        itemCode: row.itemCode,
        itemName: row.itemName,
        category: row.category,
        description: row.description,
        imagePath: row.imagePath,
        quantity: row.quantity,
        unitPrice: row.unitPrice,
        taxRate: row.taxRate,
        isOptional: row.isOptional,
        imageOffsetX: row.imageOffsetX,
        imageOffsetY: row.imageOffsetY,
        imageScaleX: row.imageScaleX,
        imageScaleY: row.imageScaleY,
      );
}

/// Catalog panel providers (independent from the main furniture screen).
final _catalogSearchProvider = StateProvider<String>((ref) => '');
final _catalogCategoryProvider = StateProvider<int?>((ref) => null);

final _catalogProvider = StreamProvider<List<ProductDetails>>((ref) {
  return ref.watch(productRepositoryProvider).watchAll(
        search: ref.watch(_catalogSearchProvider),
        categoryId: ref.watch(_catalogCategoryProvider),
        includeInactive: false,
      );
});

final _builderCategoriesProvider = FutureProvider<List<Category>>(
    (ref) => ref.watch(categoryRepositoryProvider).getAll());

class QuotationBuilderScreen extends ConsumerStatefulWidget {
  const QuotationBuilderScreen({
    super.key,
    this.quotationId,
  });

  final int? quotationId;

  @override
  ConsumerState<QuotationBuilderScreen> createState() =>
      _QuotationBuilderScreenState();
}

class _QuotationBuilderScreenState
    extends ConsumerState<QuotationBuilderScreen> {
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  int? _quotationId;
  final _customerNameCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _projectCtrl = TextEditingController();
  final _salespersonCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  final _taxCtrl = TextEditingController(text: '0');
  final _deliveryCtrl = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  final List<BuilderItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _customerNameCtrl, _numberCtrl, _projectCtrl, _salespersonCtrl,
      _notesCtrl, _termsCtrl, _taxCtrl, _deliveryCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final settings = ref.read(settingsRepositoryProvider);
      if (widget.quotationId != null) {
        final details = await ref
            .read(quotationRepositoryProvider)
            .getDetails(widget.quotationId!);
        if (details == null) {
          setState(() {
            _loadError = 'Quotation not found';
            _loading = false;
          });
          return;
        }
        final q = details.quotation;
        _quotationId = q.id;
        _customerNameCtrl.text = q.customerName;
        _numberCtrl.text = q.quotationNumber;
        _projectCtrl.text = q.projectName;
        _salespersonCtrl.text = q.salesperson;
        _notesCtrl.text = q.notes;
        _termsCtrl.text = q.terms;
        _taxCtrl.text = _trimZero(q.taxPercent);
        _deliveryCtrl.text = _trimZero(q.deliveryCharges);
        _date = q.quotationDate;
        _items.addAll(details.items.map(BuilderItem.fromRow));
      } else {
        final prefix = await settings.get(SettingKeys.quotationPrefix,
            fallback: AppDefaults.quotationPrefix);
        _numberCtrl.text = await ref
            .read(quotationRepositoryProvider)
            .nextQuotationNumber(prefix);
        _taxCtrl.text = await settings.get(SettingKeys.taxPercent,
            fallback: AppDefaults.taxPercent);
        _termsCtrl.text = await settings.get(SettingKeys.defaultTerms,
            fallback: AppDefaults.defaultTerms);
        _salespersonCtrl.text =
            await settings.get(SettingKeys.defaultSalesperson);
      }
      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loadError = 'Failed to load: $e';
        _loading = false;
      });
    }
  }

  static String _trimZero(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  double get _subtotal =>
      _items.fold(0, (sum, i) => sum + (i.isOptional ? 0 : i.lineTotal));
  double get _taxPercent {
    final v = double.tryParse(_taxCtrl.text) ?? 0;
    return v < 0 ? 0 : v;
  }

  double get _delivery {
    final v = double.tryParse(_deliveryCtrl.text) ?? 0;
    return v < 0 ? 0 : v;
  }
  double get _taxAmount => _subtotal * _taxPercent / 100;
  double get _grandTotal => _subtotal + _taxAmount + _delivery;

  void _addProduct(ProductDetails details) {
    final alreadyAdded = _items.any((i) => details.product.id != null
        ? i.productId == details.product.id
        : i.itemCode == details.product.productCode);
    if (alreadyAdded) {
      showError(context, '${details.product.name} is already added');
      return;
    }
    setState(() => _items.add(BuilderItem.fromProduct(details)));
  }

  Future<QuotationDetails?> _buildDetailsForPdf() async {
    final customerName = _customerNameCtrl.text.trim();
    if (customerName.isEmpty) {
      showError(context, 'Enter a customer name first');
      return null;
    }
    final serial =
        QuotationRepository.buildSerial(_numberCtrl.text.trim(), customerName);
    // Ephemeral objects for preview — not persisted until Save.
    final quotation = Quotation(
      id: _quotationId ?? -1,
      quotationNumber: _numberCtrl.text.trim(),
      serialNo: serial,
      customerName: customerName,
      projectName: _projectCtrl.text.trim(),
      salesperson: _salespersonCtrl.text.trim(),
      quotationDate: _date,
      taxPercent: _taxPercent,
      deliveryCharges: _delivery,
      notes: _notesCtrl.text.trim(),
      terms: _termsCtrl.text.trim(),
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
    );
    final items = <QuotationItem>[
      for (var i = 0; i < _items.length; i++)
        QuotationItem(
          id: i,
          quotationId: quotation.id,
          productId: _items[i].productId,
          itemCode: _items[i].itemCode,
          itemName: _items[i].itemName,
          category: _items[i].category,
          description: _items[i].description,
          imagePath: _items[i].imagePath,
          quantity: _items[i].quantity,
          unitPrice: _items[i].unitPrice,
          taxRate: _items[i].taxRate,
          sortOrder: i,
          isOptional: _items[i].isOptional,
          imageOffsetX: _items[i].imageOffsetX,
          imageOffsetY: _items[i].imageOffsetY,
          imageScaleX: _items[i].imageScaleX,
          imageScaleY: _items[i].imageScaleY,
        ),
    ];
    return QuotationDetails(quotation: quotation, items: items);
  }

  Future<bool> _save({bool silent = false}) async {
    final customerName = _customerNameCtrl.text.trim();
    if (customerName.isEmpty) {
      showError(context, 'Enter a customer name');
      return false;
    }
    if (_numberCtrl.text.trim().isEmpty) {
      showError(context, 'Quotation number is required');
      return false;
    }
    if (_items.isEmpty) {
      showError(context, 'Add at least one item');
      return false;
    }

    setState(() => _saving = true);
    final serial =
        QuotationRepository.buildSerial(_numberCtrl.text.trim(), customerName);

    final header = QuotationsCompanion(
      quotationNumber: Value(_numberCtrl.text.trim()),
      serialNo: Value(serial),
      customerName: Value(customerName),
      projectName: Value(_projectCtrl.text.trim()),
      salesperson: Value(_salespersonCtrl.text.trim()),
      quotationDate: Value(_date),
      taxPercent: Value(_taxPercent),
      deliveryCharges: Value(_delivery),
      notes: Value(_notesCtrl.text.trim()),
      terms: Value(_termsCtrl.text.trim()),
    );

    final items = [
      for (final item in _items)
        QuotationItemsCompanion(
          quotationId: const Value(0), // set by repository
          productId: Value(item.productId),
          itemCode: Value(item.itemCode),
          itemName: Value(item.itemName),
          category: Value(item.category),
          description: Value(item.description),
          imagePath: Value(item.imagePath),
          quantity: Value(item.quantity),
          unitPrice: Value(item.unitPrice),
          taxRate: Value(item.taxRate),
          isOptional: Value(item.isOptional),
          imageOffsetX: Value(item.imageOffsetX),
          imageOffsetY: Value(item.imageOffsetY),
          imageScaleX: Value(item.imageScaleX),
          imageScaleY: Value(item.imageScaleY),
        ),
    ];

    final result = await ref
        .read(quotationRepositoryProvider)
        .save(id: _quotationId, header: header, items: items);

    if (!mounted) return false;
    setState(() => _saving = false);
    return result.when(
      success: (id) {
        _quotationId = id;
        if (!silent) showSuccess(context, 'Quotation saved');
        return true;
      },
      failure: (msg, [_]) {
        showError(context, msg);
        return false;
      },
    );
  }

  Future<void> _preview() async {
    final details = await _buildDetailsForPdf();
    if (details == null || !mounted) return;
    final company =
        await ref.read(settingsRepositoryProvider).getCompanyInfo();
    final currency = ref.read(currencyProvider);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints:
              dialogConstraints(context, maxWidth: 900, maxHeight: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 6, 4),
                child: Row(
                  children: [
                    const Expanded(
                        child: Text('Quotation Preview',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15))),
                    IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              Expanded(
                child: PdfPreview(
                  build: (format) => ref
                      .read(pdfServiceProvider)
                      .buildQuotationPdf(
                          details: details,
                          company: company,
                          currency: currency),
                  useActions: false,
                  pdfFileName: '${details.quotation.quotationNumber}.pdf',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportPdf() async {
    final details = await _buildDetailsForPdf();
    if (details == null || !mounted) return;

    final customerLabel = details.quotation.customerName
        .replaceAll(RegExp(r'^(Mr|Mrs|Ms|Dr)\.?\s+', caseSensitive: false), '');
    final suggested =
        '${details.quotation.quotationNumber} - $customerLabel.pdf';
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save quotation PDF',
      fileName: suggested,
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (path == null || !mounted) return;

    final company =
        await ref.read(settingsRepositoryProvider).getCompanyInfo();
    final bytes = await ref.read(pdfServiceProvider).buildQuotationPdf(
        details: details,
        company: company,
        currency: ref.read(currencyProvider));
    final out = path.toLowerCase().endsWith('.pdf') ? path : '$path.pdf';
    await File(out).writeAsBytes(bytes);
    if (!mounted) return;
    showSuccess(context, 'PDF saved to $out');
  }

  Future<void> _exportExcel() async {
    final details = await _buildDetailsForPdf();
    if (details == null || !mounted) return;

    final customerLabel = details.quotation.customerName
        .replaceAll(RegExp(r'^(Mr|Mrs|Ms|Dr)\.?\s+', caseSensitive: false), '');
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Export quotation to Excel',
      fileName:
          '${details.quotation.quotationNumber} - $customerLabel.xlsx',
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (path == null || !mounted) return;

    final company =
        await ref.read(settingsRepositoryProvider).getCompanyInfo();
    final result = await ref.read(excelExportServiceProvider).exportQuotation(
        details: details, company: company, targetPath: path);
    if (!mounted) return;
    result.when(
      success: (out) => showSuccess(context, 'Excel saved to $out'),
      failure: (msg, [_]) => showError(context, msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(child: Text(_loadError!));
    }

    return Column(
      children: [
        _toolbar(),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              MaxWidthBox(
                child: Column(
                  children: [
                    _headerForm(),
                    const SizedBox(height: 12),
                    _itemsTable(),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 720) {
                          return Column(
                            children: [
                              _notesAndTerms(),
                              const SizedBox(height: 12),
                              _totalsCard(),
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _notesAndTerms()),
                            const SizedBox(width: 12),
                            SizedBox(width: 330, child: _totalsCard()),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _actionButtons(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _clearForm() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Clear form?',
      message: 'All items and customer details on this form will be '
          'cleared. Saved quotations are not affected.',
      confirmLabel: 'Clear Form',
    );
    if (!confirmed || !mounted) return;
    // Detach from whatever quotation was loaded so Save creates a brand new
    // record instead of overwriting it, and re-derive a fresh quotation
    // number/defaults exactly like opening the screen with no id would.
    final settings = ref.read(settingsRepositoryProvider);
    final prefix = await settings.get(SettingKeys.quotationPrefix,
        fallback: AppDefaults.quotationPrefix);
    final nextNumber =
        await ref.read(quotationRepositoryProvider).nextQuotationNumber(prefix);
    final taxPercent = await settings.get(SettingKeys.taxPercent,
        fallback: AppDefaults.taxPercent);
    final terms = await settings.get(SettingKeys.defaultTerms,
        fallback: AppDefaults.defaultTerms);
    final salesperson =
        await settings.get(SettingKeys.defaultSalesperson);
    if (!mounted) return;
    setState(() {
      _quotationId = null;
      _customerNameCtrl.clear();
      _numberCtrl.text = nextNumber;
      _projectCtrl.clear();
      _salespersonCtrl.text = salesperson;
      _notesCtrl.clear();
      _termsCtrl.text = terms;
      _taxCtrl.text = taxPercent;
      _deliveryCtrl.text = '0';
      _items.clear();
      _date = DateTime.now();
    });
  }

  bool get _hasContent =>
      _items.isNotEmpty ||
      _customerNameCtrl.text.trim().isNotEmpty ||
      _projectCtrl.text.trim().isNotEmpty ||
      _notesCtrl.text.trim().isNotEmpty;

  Future<void> _confirmBack() async {
    if (!_hasContent) {
      context.go('/quotations');
      return;
    }
    final confirmed = await confirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Any unsaved edits on this form will be lost.',
      confirmLabel: 'Discard',
    );
    if (confirmed && mounted) context.go('/quotations');
  }

  Widget _toolbar() {
    final colors = AppColors.of(context);
    return Container(
      color: colors.card,
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 20),
            tooltip: 'Back to quotations',
            onPressed: _confirmBack,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _quotationId == null
                      ? 'New Quotation'
                      : 'Edit ${_numberCtrl.text}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${_items.length} item(s)',
                  style: TextStyle(
                      fontSize: 11, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _items.isEmpty ? null : _preview,
            icon: const Icon(Icons.visibility_outlined, size: 16),
            label: const Text('Preview'),
          )
          
        ],
      ),
    );
  }

  // ---------------- Add-item picker dialog ----------------

  Future<void> _showProductPicker() async {
    // Reset the picker filters each time it opens.
    ref.read(_catalogSearchProvider.notifier).state = '';
    ref.read(_catalogCategoryProvider.notifier).state = null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: ConstrainedBox(
          constraints: dialogConstraints(dialogContext,
              maxWidth: 560, maxHeight: 640),
          child: StatefulBuilder(
            builder: (context, setDialogState) => Consumer(
              builder: (context, ref, _) {
                final colors = AppColors.of(context);
                final catalog = ref.watch(_catalogProvider);
                final categories =
                    ref.watch(_builderCategoriesProvider).value ?? const [];
                final selectedCategory =
                    ref.watch(_catalogCategoryProvider);
                final currency = ref.watch(currencyProvider);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                      child: Row(
                        children: [
                          const Expanded(
                            child: SectionHeader(
                                icon: Icons.chair_outlined,
                                title: 'Add Furniture'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: TextField(
                        autofocus: true,
                        onChanged: (v) => ref
                            .read(_catalogSearchProvider.notifier)
                            .state = v,
                        decoration: const InputDecoration(
                          hintText: 'Search furniture…',
                          prefixIcon: Icon(Icons.search, size: 18),
                          isDense: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: const Text('All'),
                              selected: selectedCategory == null,
                              onSelected: (_) => ref
                                  .read(_catalogCategoryProvider.notifier)
                                  .state = null,
                            ),
                          ),
                          for (final c in categories)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(c.name),
                                selected: selectedCategory == c.id,
                                onSelected: (_) => ref
                                    .read(
                                        _catalogCategoryProvider.notifier)
                                    .state = c.id,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: catalog.when(
                        loading: () => const Center(
                            child: CircularProgressIndicator()),
                        error: (e, _) =>
                            Center(child: Text('Error: $e')),
                        data: (products) => products.isEmpty
                            ? const EmptyState(
                                icon: Icons.chair_outlined,
                                title: 'No products',
                                message:
                                    'Adjust search or add furniture first.')
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                    16, 4, 16, 10),
                                itemCount: products.length,
                                itemBuilder: (context, i) {
                                  final d = products[i];
                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 8),
                                    child: Material(
                                      color: colors.card,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.radiusSmall),
                                        side: BorderSide(
                                            color: colors.border),
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.radiusSmall),
                                        hoverColor: colors.surface,
                                        onTap: () {
                                          _addProduct(d);
                                          setDialogState(() {});
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Row(
                                            children: [
                                              StoredImage(
                                                path: d.primaryImage,
                                                width: 44,
                                                height: 44,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        8),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                  children: [
                                                    Text(d.product.name,
                                                        maxLines: 1,
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600,
                                                            fontSize: 13)),
                                                    Text(
                                                      '${d.product.productCode} · '
                                                      '${Formatters.money(d.product.sellingPrice, symbol: currency)}',
                                                      style: TextStyle(
                                                          fontSize: 11,
                                                          color: colors
                                                              .textSecondary),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                  Icons.add_circle_outline,
                                                  color: colors.primary,
                                                  size: 20),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                            top: BorderSide(color: colors.border)),
                      ),
                      child: Row(
                        children: [
                          Text('${_items.length} item(s) in quotation',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary)),
                          const Spacer(),
                          FilledButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(),
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
                icon: Icons.person_outline, title: 'Client Information'),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _customerNameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Client *'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _numberCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Quotation No. *'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _datePicker(
                    label: 'Date',
                    value: _date,
                    onChanged: (d) => setState(() => _date = d),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _projectCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Project Name',
                        hintText: 'e.g. Seating'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _salespersonCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Sales Person'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(
          Formatters.date.format(value),
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }

  Widget _itemsTable() {
    final colors = AppColors.of(context);
    final currency = ref.watch(currencyProvider);
    final th = TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: SectionHeader(
              icon: Icons.chair_outlined,
              title: 'Furniture Items',
              trailing: [
                FilledButton.icon(
                  onPressed: _showProductPicker,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Item'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: EmptyState(
                icon: Icons.playlist_add,
                title: 'No items yet',
                message: 'Click "Add Item" to pick furniture '
                    'from your catalog.',
                action: OutlinedButton.icon(
                  onPressed: _showProductPicker,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Item'),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const minWidth = 760.0;
                final table = Column(
                  children: [
                    Container(
                      color: colors.surface,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          SizedBox(width: 26, child: Text('#', style: th)),
                          const SizedBox(width: 40),
                          Expanded(child: Text('Item', style: th)),
                          Expanded(child: Text('Qty', style: th)),
                          Expanded(child: Text('Unit Price', style: th)),
                          Expanded(child: Text('Option', style: th)),
                          Expanded(child: Text('Total', style: th)),
                          Expanded(child: Text('Actions', style: th)),
                        ],
                      ),
                    ),
                    for (var i = 0; i < _items.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _ItemRow(
                        key: ValueKey('item_$i'),
                        index: i,
                        item: _items[i],
                        currency: currency,
                        onChanged: () => setState(() {}),
                        onRemove: () => setState(() => _items.removeAt(i)),
                        onMoveUp: i == 0
                            ? null
                            : () => setState(() {
                                  final item = _items.removeAt(i);
                                  _items.insert(i - 1, item);
                                }),
                        onMoveDown: i == _items.length - 1
                            ? null
                            : () => setState(() {
                                  final item = _items.removeAt(i);
                                  _items.insert(i + 1, item);
                                }),
                        onEditDescription: () => _editDescription(i),
                      ),
                    ],
                  ],
                );
                if (constraints.maxWidth >= minWidth) return table;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(width: minWidth, child: table),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _editDescription(int index) async {
    final item = _items[index];
    final ctrl = TextEditingController(text: item.description);
    final codeCtrl = TextEditingController(text: item.itemCode);
    final catCtrl = TextEditingController(text: item.category);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Item — ${item.itemName}'),
        content: SizedBox(
          width: dialogConstraints(context, maxWidth: 520, maxHeight: 600)
              .maxWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Item Code'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: catCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Category heading'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  labelText: 'Description (one line per specification)',
                ),
                maxLines: 10,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Apply')),
        ],
      ),
    );
    if (saved == true) {
      setState(() {
        item.description = ctrl.text;
        item.itemCode = codeCtrl.text.trim();
        item.category = catCtrl.text.trim();
      });
    }
  }

  Widget _notesAndTerms() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
                icon: Icons.notes_outlined, title: 'Notes & Terms'),
            const SizedBox(height: 14),
            TextField(
              controller: _termsCtrl,
              decoration: const InputDecoration(
                labelText: 'Terms & Conditions',
                helperText: 'Printed under "Disclaimer" on the PDF',
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              decoration:
                  const InputDecoration(labelText: 'Additional Notes'),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalsCard() {
    final colors = AppColors.of(context);
    final currency = ref.watch(currencyProvider);

    Widget totalRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: colors.textSecondary)),
            Text(value,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.text)),
          ],
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: SectionHeader(
                icon: Icons.receipt_long_outlined, title: 'Summary'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taxCtrl,
                    decoration: const InputDecoration(
                        labelText: 'GST %', isDense: true),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _deliveryCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Delivery', isDense: true),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
          totalRow('Subtotal', Formatters.money(_subtotal, symbol: currency)),
          totalRow('GST (${_trimZero(_taxPercent)}%)',
              Formatters.money(_taxAmount, symbol: currency)),
          totalRow('Delivery & Installation',
              Formatters.money(_delivery, symbol: currency)),
          const SizedBox(height: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.10),
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Grand Total',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: colors.text)),
                Text(Formatters.money(_grandTotal, symbol: currency),
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.grandTotal)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButtons() {
    final colors = AppColors.of(context);
    final buttons = <Widget>[
      FilledButton.icon(
        onPressed: _items.isEmpty ? null : _exportPdf,
        icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
        label: const Text('Generate PDF'),
      ),
      OutlinedButton.icon(
        onPressed: _items.isEmpty ? null : _exportExcel,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.success,
          side: BorderSide(color: colors.success.withValues(alpha: 0.45)),
        ),
        icon: const Icon(Icons.table_view_outlined, size: 16),
        label: const Text('Export Excel'),
      ),
      OutlinedButton.icon(
        onPressed: _saving ? null : () => _save(),
        icon: _saving
            ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: colors.primary))
            : const Icon(Icons.save_outlined, size: 16),
        label: const Text('Save Quotation'),
      ),
      OutlinedButton.icon(
        onPressed: _clearForm,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.danger,
          side: BorderSide(color: colors.danger.withValues(alpha: 0.45)),
        ),
        icon: const Icon(Icons.refresh, size: 16),
        label: const Text('Clear Form'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          final itemWidth = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final b in buttons) SizedBox(width: itemWidth, child: b),
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: buttons[i]),
            ],
          ],
        );
      },
    );
  }
}

/// Single editable item row.
class _ItemRow extends StatefulWidget {
  const _ItemRow({
    super.key,
    required this.index,
    required this.item,
    required this.currency,
    required this.onChanged,
    required this.onRemove,
    required this.onEditDescription,
    this.onMoveUp,
    this.onMoveDown,
  });

  final int index;
  final BuilderItem item;
  final String currency;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  final VoidCallback onEditDescription;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  late final TextEditingController _qty;
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    _qty = TextEditingController(text: _fmt(widget.item.quantity));
    _price = TextEditingController(text: _fmt(widget.item.unitPrice));
  }

  @override
  void didUpdateWidget(covariant _ItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Rows are keyed by list index, so removing/reordering an item reuses
    // this State object for a different BuilderItem — resync the text
    // fields or they'll keep showing the previous item's stale values.
    if (!identical(oldWidget.item, widget.item)) {
      _qty.text = _fmt(widget.item.quantity);
      _price.text = _fmt(widget.item.unitPrice);
    }
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  void _step(double delta) {
    final next = (widget.item.quantity + delta).clamp(0, 999999).toDouble();
    widget.item.quantity = next;
    _qty.text = _fmt(next);
    widget.onChanged();
  }

  Widget _stepButton(
      {required IconData icon,
      required VoidCallback? onTap,
      required AppColors colors}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 22,
        height: 26,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: colors.border),
        ),
        child: Icon(icon,
            size: 13,
            color: onTap == null ? colors.border : colors.textSecondary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final item = widget.item;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          SizedBox(
              width: 26,
              child: Text('${widget.index + 1}',
                  style: const TextStyle(fontSize: 12))),
          StoredImage(
            path: item.imagePath,
            width: 34,
            height: 34,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                          item.itemName.isEmpty
                              ? item.itemCode
                              : item.itemName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                    ),
                    if (item.isOptional)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text('OPTION',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: colors.danger)),
                      ),
                  ],
                ),
                Text(item.itemCode,
                    style: TextStyle(
                        fontSize: 11.5, color: colors.textSecondary)),
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _stepButton(
                      icon: Icons.remove,
                      onTap: item.isOptional ? null : () => _step(-1),
                      colors: colors),
                  const SizedBox(width: 3),
                  SizedBox(
                    width: 44,
                    child: TextField(
                      controller: _qty,
                      enabled: !item.isOptional,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 4, vertical: 6)),
                      onChanged: (v) {
                        final parsed = double.tryParse(v) ?? 0;
                        widget.item.quantity =
                            parsed.clamp(0, 999999).toDouble();
                        widget.onChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 3),
                  _stepButton(
                      icon: Icons.add,
                      onTap: item.isOptional ? null : () => _step(1),
                      colors: colors),
                ],
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 90,
                child: TextField(
                  controller: _price,
                  decoration: const InputDecoration(
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 6, vertical: 6)),
                  onChanged: (v) {
                    final parsed = double.tryParse(v) ?? 0;
                    widget.item.unitPrice = parsed < 0 ? 0 : parsed;
                    widget.onChanged();
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Tooltip(
                message: 'Optional item — shown on the PDF with a red '
                    'OPTION marker; quantity is disabled and only the '
                    'price is shown',
                child: Checkbox(
                  value: item.isOptional,
                  onChanged: (v) {
                    widget.item.isOptional = v ?? false;
                    if (widget.item.isOptional) {
                      widget.item.quantity = 1;
                      _qty.text = _fmt(1);
                    }
                    widget.onChanged();
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.isOptional
                  ? Formatters.money(item.unitPrice, symbol: widget.currency)
                  : Formatters.money(item.lineTotal,
                      symbol: widget.currency),
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: item.isOptional
                      ? colors.textSecondary
                      : colors.text),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                PopupMenuButton<String>(
                  tooltip: 'Item actions',
                  iconSize: 18,
                  onSelected: (a) {
                    switch (a) {
                      case 'edit':
                        widget.onEditDescription();
                      case 'up':
                        widget.onMoveUp?.call();
                      case 'down':
                        widget.onMoveDown?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                        value: 'edit', child: Text('Edit details')),
                    if (widget.onMoveUp != null)
                      const PopupMenuItem(
                          value: 'up', child: Text('Move up')),
                    if (widget.onMoveDown != null)
                      const PopupMenuItem(
                          value: 'down', child: Text('Move down')),
                  ],
                ),
                IconButton(
                  iconSize: 18,
                  tooltip: 'Remove',
                  icon: Icon(Icons.delete_outline, color: colors.danger),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
