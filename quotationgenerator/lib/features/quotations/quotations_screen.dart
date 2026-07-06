import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/quotation_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../shared/widgets/common.dart';
import 'quotation_shared.dart';

final _searchProvider = StateProvider<String>((ref) => '');
final _statusFilterProvider = StateProvider<QuotationStatus?>((ref) => null);

final quotationsStreamProvider =
    StreamProvider<List<QuotationSummary>>((ref) {
  return ref.watch(quotationRepositoryProvider).watchAll(
        search: ref.watch(_searchProvider),
        status: ref.watch(_statusFilterProvider),
      );
});

class QuotationsScreen extends ConsumerWidget {
  const QuotationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotations = ref.watch(quotationsStreamProvider);
    final statusFilter = ref.watch(_statusFilterProvider);
    final currency = ref.watch(currencyProvider);

    return PageScaffold(
      title: 'Quotations',
      subtitle: 'Create, manage and export quotations',
      actions: [
        SearchField(
          hint: 'Search quotations…',
          onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
          width: 260,
        ),
        const SizedBox(width: 12),
        DropdownMenu<QuotationStatus?>(
          width: 160,
          initialSelection: statusFilter,
          hintText: 'All statuses',
          requestFocusOnTap: false,
          inputDecorationTheme: const InputDecorationTheme(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12),
          ),
          dropdownMenuEntries: [
            const DropdownMenuEntry<QuotationStatus?>(
                value: null, label: 'All statuses'),
            for (final s in QuotationStatus.values)
              DropdownMenuEntry<QuotationStatus?>(
                  value: s, label: quotationStatusLabel(s)),
          ],
          onSelected: (v) =>
              ref.read(_statusFilterProvider.notifier).state = v,
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: () => context.go('/quotations/new'),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('New Quotation'),
        ),
      ],
      body: quotations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Failed to load quotations: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.description_outlined,
              title: 'No quotations found',
              message: 'Create your first quotation to get started.',
              action: FilledButton.icon(
                onPressed: () => context.go('/quotations/new'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Quotation'),
              ),
            );
          }
          return Card(
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (a, b) => const Divider(height: 1),
              itemBuilder: (context, i) =>
                  _QuotationTile(summary: list[i], currency: currency),
            ),
          );
        },
      ),
    );
  }
}

class _QuotationTile extends ConsumerWidget {
  const _QuotationTile({required this.summary, required this.currency});

  final QuotationSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = summary.quotation;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      onTap: () => context.go('/quotations/${q.id}'),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.description_outlined,
            color: AppTheme.accent, size: 22),
      ),
      title: Row(
        children: [
          Text(q.quotationNumber,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 10),
          quotationStatusChip(q.status),
        ],
      ),
      subtitle: Text(
        '${summary.customerName}'
        '${summary.companyName.isNotEmpty ? ' · ${summary.companyName}' : ''}'
        ' · ${Formatters.date.format(q.quotationDate)}'
        ' · ${summary.itemCount} item(s)',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Formatters.money(summary.total, symbol: currency),
            style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppTheme.accent),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Actions',
            onSelected: (action) => _handleAction(context, ref, action),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'open', child: Text('Open')),
              const PopupMenuItem(
                  value: 'duplicate', child: Text('Duplicate')),
              const PopupMenuItem(
                  value: 'excel', child: Text('Export Excel')),
              const PopupMenuDivider(),
              for (final s in QuotationStatus.values)
                if (s != q.status)
                  PopupMenuItem(
                      value: 'status:${s.name}',
                      child:
                          Text('Mark as ${quotationStatusLabel(s)}')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
      BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(quotationRepositoryProvider);
    final q = summary.quotation;

    if (action == 'open') {
      context.go('/quotations/${q.id}');
      return;
    }
    if (action == 'excel') {
      final details = await repo.getDetails(q.id);
      if (details == null || !context.mounted) return;
      final customerLabel = details.customer.customerName.replaceAll(
          RegExp(r'^(Mr|Mrs|Ms|Dr)\.?\s+', caseSensitive: false), '');
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Export quotation to Excel',
        fileName: '${q.quotationNumber} - $customerLabel.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );
      if (path == null || !context.mounted) return;
      final company =
          await ref.read(settingsRepositoryProvider).getCompanyInfo();
      final result = await ref
          .read(excelExportServiceProvider)
          .exportQuotation(
              details: details, company: company, targetPath: path);
      if (!context.mounted) return;
      result.when(
        success: (out) => showSuccess(context, 'Excel saved to $out'),
        failure: (msg, [_]) => showError(context, msg),
      );
      return;
    }
    if (action == 'duplicate') {
      final prefix = await ref
          .read(settingsRepositoryProvider)
          .get(SettingKeys.quotationPrefix,
              fallback: AppDefaults.quotationPrefix);
      final newNumber = await repo.nextQuotationNumber(prefix);
      final result = await repo.duplicate(q.id, newNumber);
      if (!context.mounted) return;
      result.when(
        success: (id) {
          showSuccess(context, 'Duplicated as $newNumber');
          context.go('/quotations/$id');
        },
        failure: (msg, [_]) => showError(context, msg),
      );
      return;
    }
    if (action.startsWith('status:')) {
      final status = QuotationStatus.values
          .firstWhere((s) => s.name == action.substring(7));
      final result = await repo.updateStatus(q.id, status);
      if (!context.mounted) return;
      result.when(
        success: (_) => showSuccess(
            context, 'Marked as ${quotationStatusLabel(status)}'),
        failure: (msg, [_]) => showError(context, msg),
      );
      return;
    }
    if (action == 'delete') {
      final confirmed = await confirmDialog(
        context,
        title: 'Delete quotation?',
        message:
            '${q.quotationNumber} will be permanently deleted along with '
            'all its items.',
      );
      if (!confirmed || !context.mounted) return;
      final result = await repo.delete(q.id);
      if (!context.mounted) return;
      result.when(
        success: (_) => showSuccess(context, 'Quotation deleted'),
        failure: (msg, [_]) => showError(context, msg),
      );
    }
  }
}
