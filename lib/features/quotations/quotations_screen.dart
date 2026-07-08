import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/quotation_repository.dart';
import '../../shared/widgets/common.dart';

final _searchProvider = StateProvider<String>((ref) => '');

final quotationsStreamProvider =
    StreamProvider<List<QuotationSummary>>((ref) {
  return ref.watch(quotationRepositoryProvider).watchAll(
        search: ref.watch(_searchProvider),
      );
});

class QuotationsScreen extends ConsumerWidget {
  const QuotationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotations = ref.watch(quotationsStreamProvider);
    final currency = ref.watch(currencyProvider);

    final th = tableHeaderStyle(context);
    final count = quotations.value?.length ?? 0;

    return PageScaffold(
      title: 'Quotations',
      subtitle: 'Create, manage and export quotations',
      body: TableCard(
        toolbarLeading: [
          SearchField(
            hint: 'Search quotations…',
            onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
            width: 260,
          ),
        ],
        toolbarActions: [
          FilledButton.icon(
            onPressed: () => context.go('/quotations/new'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Quotation'),
          ),
        ],
        header: Row(
          children: [
            SizedBox(width: 34, child: Text('#', style: th)),
            Expanded(child: Text('Quote No.', style: th)),
            Expanded(child: Text('Client', style: th)),
            Expanded(child: Text('Date', style: th)),
            Expanded(child: Text('Items', style: th)),
            Expanded(child: Text('Total', style: th)),
            Expanded(child: Text('Action', style: th)),
          ],
        ),
        footerText: '$count ${count == 1 ? 'entry' : 'entries'}',
        minTableWidth: 860,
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
            return ListView.separated(
              itemCount: list.length,
              separatorBuilder: (a, b) => const Divider(height: 1),
              itemBuilder: (context, i) => _QuotationRow(
                  index: i, summary: list[i], currency: currency),
            );
          },
        ),
      ),
    );
  }
}

class _QuotationRow extends ConsumerStatefulWidget {
  const _QuotationRow({
    required this.index,
    required this.summary,
    required this.currency,
  });

  final int index;
  final QuotationSummary summary;
  final String currency;

  @override
  ConsumerState<_QuotationRow> createState() => _QuotationRowState();
}

class _QuotationRowState extends ConsumerState<_QuotationRow> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final summary = widget.summary;
    final currency = widget.currency;
    final index = widget.index;
    final q = summary.quotation;
    return InkWell(
      onTap: () => context.go('/quotations/${q.id}'),
      hoverColor: colors.surface.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            SizedBox(
                width: 34,
                child: Text('${index + 1}',
                    style: const TextStyle(fontSize: 12.5))),
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.description_outlined,
                        color: colors.primary, size: 15),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(q.quotationNumber,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(summary.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5)),
            ),
            Expanded(
              child: Text(Formatters.date.format(q.quotationDate),
                  style: TextStyle(
                      fontSize: 12, color: colors.textSecondary)),
            ),
            Expanded(
              child: Text('${summary.itemCount}',
                  style: const TextStyle(fontSize: 12.5)),
            ),
            Expanded(
              child: Text(
                Formatters.money(summary.total, symbol: currency),
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: colors.primary),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  IconButton(
                    iconSize: 17,
                    tooltip: 'Open',
                    icon: Icon(Icons.edit_outlined, color: colors.primary),
                    onPressed:
                        _busy ? null : () => _handleAction(context, 'open'),
                  ),
                  IconButton(
                    iconSize: 17,
                    tooltip: 'Save PDF',
                    icon: Icon(Icons.picture_as_pdf_outlined,
                        color: colors.danger),
                    onPressed:
                        _busy ? null : () => _handleAction(context, 'pdf'),
                  ),
                  IconButton(
                    iconSize: 17,
                    tooltip: 'Export Excel',
                    icon: Icon(Icons.table_view_outlined,
                        color: colors.success),
                    onPressed:
                        _busy ? null : () => _handleAction(context, 'excel'),
                  ),
                  IconButton(
                    iconSize: 17,
                    tooltip: 'Delete',
                    icon: Icon(Icons.delete_outline, color: colors.danger),
                    onPressed:
                        _busy ? null : () => _handleAction(context, 'delete'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, String action) async {
    final summary = widget.summary;
    if (action == 'open') {
      context.go('/quotations/${summary.quotation.id}');
      return;
    }
    setState(() => _busy = true);
    try {
      await _runAction(context, action);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runAction(BuildContext context, String action) async {
    final repo = ref.read(quotationRepositoryProvider);
    final q = widget.summary.quotation;

    if (action == 'pdf') {
      final details = await repo.getDetails(q.id);
      if (details == null || !context.mounted) return;
      final customerLabel = details.quotation.customerName.replaceAll(
          RegExp(r'^(Mr|Mrs|Ms|Dr)\.?\s+', caseSensitive: false), '');
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save quotation PDF',
        fileName: '${q.quotationNumber} - $customerLabel.pdf',
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (path == null || !context.mounted) return;
      final company =
          await ref.read(settingsRepositoryProvider).getCompanyInfo();
      final bytes = await ref.read(pdfServiceProvider).buildQuotationPdf(
          details: details,
          company: company,
          currency: ref.read(currencyProvider));
      final out = path.toLowerCase().endsWith('.pdf') ? path : '$path.pdf';
      await File(out).writeAsBytes(bytes);
      if (!context.mounted) return;
      showSuccess(context, 'PDF saved to $out');
      return;
    }
    if (action == 'excel') {
      final details = await repo.getDetails(q.id);
      if (details == null || !context.mounted) return;
      final customerLabel = details.quotation.customerName.replaceAll(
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
