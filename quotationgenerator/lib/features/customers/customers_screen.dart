import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/database/app_database.dart';
import '../../shared/widgets/common.dart';
import '../quotations/quotation_shared.dart';

final _searchProvider = StateProvider<String>((ref) => '');

final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  final search = ref.watch(_searchProvider);
  return ref.watch(customerRepositoryProvider).watchAll(search: search);
});

final customerHistoryProvider =
    StreamProvider.family<List<Quotation>, int>((ref, customerId) {
  return ref
      .watch(customerRepositoryProvider)
      .watchQuotationHistory(customerId);
});

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersStreamProvider);

    return PageScaffold(
      title: 'Customers',
      subtitle: 'Client directory and quotation history',
      actions: [
        SearchField(
          hint: 'Search customers…',
          onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: () => showCustomerEditor(context, ref),
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: const Text('Add Customer'),
        ),
      ],
      body: customers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load customers: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.people_outline,
              title: 'No customers yet',
              message: 'Add your first customer to start quoting.',
              action: FilledButton.icon(
                onPressed: () => showCustomerEditor(context, ref),
                icon: const Icon(Icons.person_add_outlined, size: 18),
                label: const Text('Add Customer'),
              ),
            );
          }
          return Card(
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (a, b) => const Divider(height: 1),
              itemBuilder: (context, i) => _CustomerTile(customer: list[i]),
            ),
          );
        },
      ),
    );
  }
}

class _CustomerTile extends ConsumerWidget {
  const _CustomerTile({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitleParts = [
      if (customer.companyName.isNotEmpty) customer.companyName,
      if (customer.phone.isNotEmpty) customer.phone,
      if (customer.city.isNotEmpty) customer.city,
    ];
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: AppTheme.accent.withValues(alpha: 0.12),
        foregroundColor: AppTheme.accent,
        child: Text(customer.customerName.isEmpty
            ? '?'
            : customer.customerName
                .trim()
                .split(RegExp(r'\s+'))
                .map((w) => w[0])
                .take(2)
                .join()
                .toUpperCase()),
      ),
      title: Text(customer.customerName,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitleParts.isEmpty
          ? null
          : Text(subtitleParts.join('  ·  '),
              maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => _showDetails(context, ref),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.description_outlined, size: 20),
            tooltip: 'New quotation',
            onPressed: () =>
                context.go('/quotations/new?customerId=${customer.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: 'Edit',
            onPressed: () =>
                showCustomerEditor(context, ref, customer: customer),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: 'Delete',
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete customer?',
      message: '"${customer.customerName}" will be permanently deleted.',
    );
    if (!confirmed || !context.mounted) return;
    final result =
        await ref.read(customerRepositoryProvider).delete(customer.id);
    if (!context.mounted) return;
    result.when(
      success: (_) => showSuccess(context, 'Customer deleted'),
      failure: (msg, [_]) => showError(context, msg),
    );
  }

  void _showDetails(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 620),
          child: _CustomerDetails(customer: customer),
        ),
      ),
    );
  }
}

class _CustomerDetails extends ConsumerWidget {
  const _CustomerDetails({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(customerHistoryProvider(customer.id));

    Widget info(String label, String value) {
      if (value.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary))),
            Expanded(
                child:
                    Text(value, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(customer.customerName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          info('Company', customer.companyName),
          info('Phone', customer.phone),
          info('Email', customer.email),
          info('Address', customer.address),
          info('City', customer.city),
          info('Country', customer.country),
          info('NTN', customer.ntn),
          info('GST Number', customer.gstNumber),
          info('Notes', customer.notes),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 4),
          const Text('Quotation History',
              style:
                  TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Flexible(
            child: history.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Failed to load history: $e'),
              data: (quotations) => quotations.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('No quotations yet',
                          style:
                              TextStyle(color: AppTheme.textSecondary)),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: quotations.length,
                      separatorBuilder: (a, b) =>
                          const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final q = quotations[i];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(q.quotationNumber,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                          subtitle: Text(
                              Formatters.date.format(q.quotationDate)),
                          trailing: quotationStatusChip(q.status),
                          onTap: () {
                            Navigator.of(context).pop();
                            context.go('/quotations/${q.id}');
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the add/edit customer dialog. Returns the saved customer, if any.
Future<Customer?> showCustomerEditor(BuildContext context, WidgetRef ref,
    {Customer? customer}) async {
  final formKey = GlobalKey<FormState>();
  final company = TextEditingController(text: customer?.companyName ?? '');
  final name = TextEditingController(text: customer?.customerName ?? '');
  final phone = TextEditingController(text: customer?.phone ?? '');
  final email = TextEditingController(text: customer?.email ?? '');
  final address = TextEditingController(text: customer?.address ?? '');
  final city = TextEditingController(text: customer?.city ?? '');
  final country =
      TextEditingController(text: customer?.country ?? 'Pakistan');
  final ntn = TextEditingController(text: customer?.ntn ?? '');
  final gst = TextEditingController(text: customer?.gstNumber ?? '');
  final notes = TextEditingController(text: customer?.notes ?? '');

  Widget row(Widget a, Widget b) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b)
        ],
      );

  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(customer == null ? 'Add Customer' : 'Edit Customer'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row(
                  TextFormField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(
                        labelText: 'Customer Name *'),
                    validator: (v) =>
                        Validators.required(v, 'Customer name'),
                  ),
                  TextFormField(
                    controller: company,
                    decoration:
                        const InputDecoration(labelText: 'Company Name'),
                  ),
                ),
                const SizedBox(height: 12),
                row(
                  TextFormField(
                    controller: phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    validator: Validators.phone,
                  ),
                  TextFormField(
                    controller: email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: Validators.email,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: address,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 12),
                row(
                  TextFormField(
                    controller: city,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                  TextFormField(
                    controller: country,
                    decoration:
                        const InputDecoration(labelText: 'Country'),
                  ),
                ),
                const SizedBox(height: 12),
                row(
                  TextFormField(
                    controller: ntn,
                    decoration: const InputDecoration(
                        labelText: 'NTN (optional)'),
                  ),
                  TextFormField(
                    controller: gst,
                    decoration: const InputDecoration(
                        labelText: 'GST Number (optional)'),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notes,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.of(context).pop(true);
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );

  if (saved != true || !context.mounted) return null;

  final data = CustomersCompanion(
    companyName: Value(company.text.trim()),
    customerName: Value(name.text.trim()),
    phone: Value(phone.text.trim()),
    email: Value(email.text.trim()),
    address: Value(address.text.trim()),
    city: Value(city.text.trim()),
    country: Value(country.text.trim()),
    ntn: Value(ntn.text.trim()),
    gstNumber: Value(gst.text.trim()),
    notes: Value(notes.text.trim()),
  );

  final repo = ref.read(customerRepositoryProvider);
  if (customer == null) {
    final result = await repo.create(data);
    if (!context.mounted) return null;
    return result.when(
      success: (created) {
        showSuccess(context, 'Customer added');
        return created;
      },
      failure: (msg, [_]) {
        showError(context, msg);
        return null;
      },
    );
  } else {
    final result = await repo.update(customer.id, data);
    if (!context.mounted) return null;
    return result.when(
      success: (_) {
        showSuccess(context, 'Customer updated');
        return customer;
      },
      failure: (msg, [_]) {
        showError(context, msg);
        return null;
      },
    );
  }
}
