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
import '../../data/database/app_database.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/quotation_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../shared/widgets/common.dart';
import '../customers/customers_screen.dart' show showCustomerEditor;
import 'quotation_shared.dart';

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
    this.discount = 0,
    this.taxRate = 0,
    this.isOptional = false,
  });

  int? productId;
  String itemCode;
  String itemName;
  String category;
  String description;
  String imagePath;
  double quantity;
  double unitPrice;
  double discount;
  double taxRate;
  bool isOptional;

  double get lineTotal => quantity * unitPrice * (1 - discount / 100);

  factory BuilderItem.fromProduct(ProductDetails details) {
    final p = details.product;
    final descriptionParts = [
      p.description,
      if (p.warranty.isNotEmpty && !p.description.contains(p.warranty))
        p.warranty,
      if (p.dimensions.isNotEmpty && !p.description.contains(p.dimensions))
        'Size: ${p.dimensions}',
    ].where((s) => s.trim().isNotEmpty);
    return BuilderItem(
      productId: p.id,
      itemCode: p.productCode,
      itemName: p.name,
      category: details.categoryName,
      description: descriptionParts.join('\n'),
      imagePath: details.primaryImage ?? '',
      quantity: 1,
      unitPrice: p.sellingPrice,
      discount: p.discount,
      taxRate: p.taxRate,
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
        discount: row.discount,
        taxRate: row.taxRate,
        isOptional: row.isOptional,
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

final _builderCustomersProvider = FutureProvider<List<Customer>>(
    (ref) => ref.watch(customerRepositoryProvider).getAll());

class QuotationBuilderScreen extends ConsumerStatefulWidget {
  const QuotationBuilderScreen({
    super.key,
    this.quotationId,
    this.initialCustomerId,
  });

  final int? quotationId;
  final int? initialCustomerId;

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
  int? _customerId;
  final _numberCtrl = TextEditingController();
  final _projectCtrl = TextEditingController();
  final _salespersonCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  final _taxCtrl = TextEditingController(text: '0');
  final _deliveryCtrl = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  DateTime? _expiryDate;
  QuotationStatus _status = QuotationStatus.draft;
  final List<BuilderItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _numberCtrl, _projectCtrl, _salespersonCtrl, _notesCtrl, _termsCtrl,
      _taxCtrl, _deliveryCtrl,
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
        _customerId = q.customerId;
        _numberCtrl.text = q.quotationNumber;
        _projectCtrl.text = q.projectName;
        _salespersonCtrl.text = q.salesperson;
        _notesCtrl.text = q.notes;
        _termsCtrl.text = q.terms;
        _taxCtrl.text = _trimZero(q.taxPercent);
        _deliveryCtrl.text = _trimZero(q.deliveryCharges);
        _date = q.quotationDate;
        _expiryDate = q.expiryDate;
        _status = q.status;
        _items.addAll(details.items.map(BuilderItem.fromRow));
      } else {
        _customerId = widget.initialCustomerId;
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

  double get _subtotal => _items
      .where((i) => !i.isOptional)
      .fold(0, (sum, i) => sum + i.lineTotal);
  double get _taxPercent => double.tryParse(_taxCtrl.text) ?? 0;
  double get _delivery => double.tryParse(_deliveryCtrl.text) ?? 0;
  double get _taxAmount => _subtotal * _taxPercent / 100;
  double get _grandTotal => _subtotal + _taxAmount + _delivery;

  void _addProduct(ProductDetails details) {
    setState(() => _items.add(BuilderItem.fromProduct(details)));
  }

  Future<QuotationDetails?> _buildDetailsForPdf() async {
    if (_customerId == null) {
      showError(context, 'Select a customer first');
      return null;
    }
    final customer = await ref
        .read(customerRepositoryProvider)
        .getById(_customerId!);
    if (customer == null) {
      if (mounted) showError(context, 'Customer not found');
      return null;
    }
    final serial = QuotationRepository.buildSerial(
        _numberCtrl.text.trim(), customer.customerName);
    // Ephemeral objects for preview — not persisted until Save.
    final quotation = Quotation(
      id: _quotationId ?? -1,
      quotationNumber: _numberCtrl.text.trim(),
      serialNo: serial,
      customerId: customer.id,
      projectName: _projectCtrl.text.trim(),
      salesperson: _salespersonCtrl.text.trim(),
      quotationDate: _date,
      expiryDate: _expiryDate,
      status: _status,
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
          discount: _items[i].discount,
          taxRate: _items[i].taxRate,
          sortOrder: i,
          isOptional: _items[i].isOptional,
        ),
    ];
    return QuotationDetails(
        quotation: quotation, customer: customer, items: items);
  }

  Future<bool> _save({bool silent = false}) async {
    if (_customerId == null) {
      showError(context, 'Select a customer');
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
    final customer =
        await ref.read(customerRepositoryProvider).getById(_customerId!);
    final serial = QuotationRepository.buildSerial(
        _numberCtrl.text.trim(), customer?.customerName ?? '');

    final header = QuotationsCompanion(
      quotationNumber: Value(_numberCtrl.text.trim()),
      serialNo: Value(serial),
      customerId: Value(_customerId!),
      projectName: Value(_projectCtrl.text.trim()),
      salesperson: Value(_salespersonCtrl.text.trim()),
      quotationDate: Value(_date),
      expiryDate: Value(_expiryDate),
      status: Value(_status),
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
          discount: Value(item.discount),
          taxRate: Value(item.taxRate),
          isOptional: Value(item.isOptional),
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
          constraints: const BoxConstraints(maxWidth: 900, maxHeight: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
                child: Row(
                  children: [
                    const Expanded(
                        child: Text('Quotation Preview',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16))),
                    IconButton(
                        icon: const Icon(Icons.close),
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
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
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

    final customerLabel = details.customer.customerName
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

    final customerLabel = details.customer.customerName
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

  Future<void> _print() async {
    final details = await _buildDetailsForPdf();
    if (details == null || !mounted) return;
    final company =
        await ref.read(settingsRepositoryProvider).getCompanyInfo();
    final currency = ref.read(currencyProvider);
    await Printing.layoutPdf(
      name: details.quotation.quotationNumber,
      onLayout: (format) => ref.read(pdfServiceProvider).buildQuotationPdf(
          details: details, company: company, currency: currency),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 340, child: _catalogPanel()),
              const VerticalDivider(width: 1),
              Expanded(child: _quotationPanel()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back to quotations',
            onPressed: () => context.go('/quotations'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _quotationId == null
                      ? 'New Quotation'
                      : 'Edit ${_numberCtrl.text}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${_items.length} item(s)',
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _items.isEmpty ? null : _preview,
            icon: const Icon(Icons.visibility_outlined, size: 18),
            label: const Text('Preview'),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: _items.isEmpty ? null : _exportPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: const Text('Generate PDF'),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: _items.isEmpty ? null : _exportExcel,
            icon: const Icon(Icons.table_view_outlined, size: 18),
            label: const Text('Export Excel'),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: _items.isEmpty ? null : _print,
            icon: const Icon(Icons.print_outlined, size: 18),
            label: const Text('Print'),
          ),
          const SizedBox(width: 10),
          FilledButton.icon(
            onPressed: _saving ? null : () => _save(),
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_outlined, size: 18),
            label: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------- Catalog panel (left) ----------------

  Widget _catalogPanel() {
    final catalog = ref.watch(_catalogProvider);
    final categories =
        ref.watch(_builderCategoriesProvider).value ?? const [];
    final selectedCategory = ref.watch(_catalogCategoryProvider);
    final currency = ref.watch(currencyProvider);

    return Container(
      color: AppTheme.surfaceGrey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (v) =>
                  ref.read(_catalogSearchProvider.notifier).state = v,
              decoration: const InputDecoration(
                hintText: 'Search catalog…',
                prefixIcon: Icon(Icons.search, size: 20),
                isDense: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          .read(_catalogCategoryProvider.notifier)
                          .state = c.id,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: catalog.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (products) => products.isEmpty
                  ? const EmptyState(
                      icon: Icons.chair_outlined,
                      title: 'No products',
                      message: 'Adjust search or add furniture first.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      itemCount: products.length,
                      itemBuilder: (context, i) {
                        final d = products[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onDoubleTap: () => _addProduct(d),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Row(
                                  children: [
                                    StoredImage(
                                      path: d.primaryImage,
                                      width: 52,
                                      height: 52,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(d.product.name,
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w600,
                                                  fontSize: 13)),
                                          Text(
                                            '${d.product.productCode} · '
                                            '${Formatters.money(d.product.sellingPrice, symbol: currency)}',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme
                                                    .textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Add to quotation',
                                      icon: const Icon(
                                          Icons.add_circle_outline,
                                          color: AppTheme.accent),
                                      onPressed: () => _addProduct(d),
                                    ),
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
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text('Tip: double-click a product to add it',
                style: TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  // ---------------- Quotation panel (right) ----------------

  Widget _quotationPanel() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [
              _headerForm(),
              const SizedBox(height: 16),
              _itemsTable(),
              const SizedBox(height: 16),
              _notesAndTerms(),
            ],
          ),
        ),
        const Divider(height: 1),
        _totalsFooter(),
      ],
    );
  }

  Widget _headerForm() {
    final customers =
        ref.watch(_builderCustomersProvider).value ?? const [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(
                        'customer_${customers.length}_$_customerId'),
                    initialValue: customers.any((c) => c.id == _customerId)
                        ? _customerId
                        : null,
                    decoration:
                        const InputDecoration(labelText: 'Customer *'),
                    items: [
                      for (final c in customers)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            c.companyName.isEmpty
                                ? c.customerName
                                : '${c.customerName} — ${c.companyName}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _customerId = v),
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'New customer',
                  child: OutlinedButton(
                    onPressed: () async {
                      final created =
                          await showCustomerEditor(context, ref);
                      if (created != null) {
                        ref.invalidate(_builderCustomersProvider);
                        setState(() => _customerId = created.id);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(14)),
                    child: const Icon(Icons.person_add_outlined, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _numberCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Quotation Number *'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _datePicker(
                    label: 'Date',
                    value: _date,
                    onChanged: (d) => setState(() => _date = d),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _datePicker(
                    label: 'Expiry Date',
                    value: _expiryDate,
                    optional: true,
                    onChanged: (d) => setState(() => _expiryDate = d),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<QuotationStatus>(
                    initialValue: _status,
                    decoration:
                        const InputDecoration(labelText: 'Status'),
                    items: [
                      for (final s in QuotationStatus.values)
                        DropdownMenuItem(
                            value: s,
                            child:
                                Text(quotationStatusLabel(s))),
                    ],
                    onChanged: (v) => setState(
                        () => _status = v ?? QuotationStatus.draft),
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
    required DateTime? value,
    required ValueChanged<DateTime> onChanged,
    bool optional = false,
  }) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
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
          value == null
              ? (optional ? '—' : '')
              : Formatters.date.format(value),
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  Widget _itemsTable() {
    if (_items.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: EmptyState(
            icon: Icons.playlist_add,
            title: 'No items yet',
            message:
                'Double-click products in the catalog on the left to add them.',
          ),
        ),
      );
    }

    final currency = ref.watch(currencyProvider);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppTheme.surfaceGrey,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: const Row(
              children: [
                SizedBox(width: 30, child: Text('#', style: _th)),
                SizedBox(width: 46),
                Expanded(flex: 3, child: Text('Item', style: _th)),
                SizedBox(width: 70, child: Text('Qty', style: _th)),
                SizedBox(
                    width: 90,
                    child: Text('Unit Price',
                        style: _th, textAlign: TextAlign.right)),
                SizedBox(
                    width: 70,
                    child: Text('Disc %',
                        style: _th, textAlign: TextAlign.right)),
                SizedBox(
                    width: 44,
                    child: Text('Opt.',
                        style: _th, textAlign: TextAlign.center)),
                SizedBox(
                    width: 96,
                    child: Text('Total',
                        style: _th, textAlign: TextAlign.right)),
                SizedBox(width: 68),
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
      ),
    );
  }

  static const _th = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppTheme.textSecondary);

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
          width: 520,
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: catCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Category heading'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
            TextField(
              controller: _termsCtrl,
              decoration: const InputDecoration(
                labelText: 'Terms & Conditions',
                helperText: 'Printed under "Disclaimer" on the PDF',
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 12),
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

  Widget _totalsFooter() {
    final currency = ref.watch(currencyProvider);

    Widget totalRow(String label, String value, {bool bold = false}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: bold ? 15 : 13,
                    fontWeight:
                        bold ? FontWeight.w700 : FontWeight.w400,
                    color: bold
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary)),
            Text(value,
                style: TextStyle(
                    fontSize: bold ? 16 : 13,
                    fontWeight:
                        bold ? FontWeight.w700 : FontWeight.w500,
                    color:
                        bold ? AppTheme.accent : AppTheme.textPrimary)),
          ],
        ),
      );
    }

    return Container(
      color: AppTheme.cardGrey,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 140,
            child: TextField(
              controller: _taxCtrl,
              decoration: const InputDecoration(
                  labelText: 'GST %', isDense: true),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: TextField(
              controller: _deliveryCtrl,
              decoration: const InputDecoration(
                  labelText: 'Delivery & Installation', isDense: true),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 300,
            child: Column(
              children: [
                totalRow('Subtotal',
                    Formatters.money(_subtotal, symbol: currency)),
                totalRow('GST @ ${_trimZero(_taxPercent)}%',
                    Formatters.money(_taxAmount, symbol: currency)),
                totalRow('Delivery & Installation',
                    Formatters.money(_delivery, symbol: currency)),
                const Divider(height: 10),
                totalRow('Grand Total',
                    Formatters.money(_grandTotal, symbol: currency),
                    bold: true),
              ],
            ),
          ),
        ],
      ),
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
  late final TextEditingController _disc;

  @override
  void initState() {
    super.initState();
    _qty = TextEditingController(text: _fmt(widget.item.quantity));
    _price = TextEditingController(text: _fmt(widget.item.unitPrice));
    _disc = TextEditingController(text: _fmt(widget.item.discount));
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    _disc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          SizedBox(
              width: 30,
              child: Text('${widget.index + 1}',
                  style: const TextStyle(fontSize: 13))),
          StoredImage(
            path: item.imagePath,
            width: 38,
            height: 38,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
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
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Text('OPTION',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: Color(0xFFC62828))),
                      ),
                  ],
                ),
                Text(item.itemCode,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          SizedBox(
            width: 70,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextField(
                controller: _qty,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
                onChanged: (v) {
                  widget.item.quantity = double.tryParse(v) ?? 0;
                  widget.onChanged();
                },
              ),
            ),
          ),
          SizedBox(
            width: 90,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextField(
                controller: _price,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
                onChanged: (v) {
                  widget.item.unitPrice = double.tryParse(v) ?? 0;
                  widget.onChanged();
                },
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextField(
                controller: _disc,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
                onChanged: (v) {
                  widget.item.discount =
                      (double.tryParse(v) ?? 0).clamp(0, 100);
                  widget.onChanged();
                },
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Tooltip(
              message: 'Optional item — shown on the PDF with a red '
                  'OPTION marker and excluded from totals',
              child: Checkbox(
                value: item.isOptional,
                onChanged: (v) {
                  widget.item.isOptional = v ?? false;
                  widget.onChanged();
                },
              ),
            ),
          ),
          SizedBox(
            width: 96,
            child: Text(
              item.isOptional
                  ? '—'
                  : Formatters.money(item.lineTotal,
                      symbol: widget.currency),
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: item.isOptional
                      ? AppTheme.textSecondary
                      : AppTheme.textPrimary),
            ),
          ),
          SizedBox(
            width: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
                  icon: const Icon(Icons.close),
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
