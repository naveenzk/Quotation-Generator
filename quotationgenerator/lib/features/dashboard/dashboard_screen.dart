import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/quotation_repository.dart';
import '../../shared/widgets/common.dart';
import '../customers/customers_screen.dart'
    show customersStreamProvider, showCustomerEditor;
import '../products/product_editor.dart';
import '../quotations/quotation_shared.dart';
import '../quotations/quotations_screen.dart' show quotationsStreamProvider;

/// Aggregated dashboard statistics.
class DashboardStats {
  const DashboardStats({
    required this.customers,
    required this.products,
    required this.quotations,
    required this.revenue,
  });

  final int customers;
  final int products;
  final int quotations;
  final double revenue;
}

final dashboardStatsProvider = Provider<AsyncValue<DashboardStats>>((ref) {
  final quotations = ref.watch(quotationsStreamProvider);
  final customers = ref.watch(customersStreamProvider);

  return quotations.when(
    loading: () => const AsyncValue.loading(),
    error: AsyncValue.error,
    data: (qs) => customers.when(
      loading: () => const AsyncValue.loading(),
      error: AsyncValue.error,
      data: (cs) {
        // Revenue counts approved quotations only.
        final revenue = qs
            .where((q) => q.quotation.status == QuotationStatus.approved)
            .fold<double>(0, (sum, q) => sum + q.total);
        return AsyncValue.data(DashboardStats(
          customers: cs.length,
          products: -1, // filled by separate provider below
          quotations: qs.length,
          revenue: revenue,
        ));
      },
    ),
  );
});

final _productCountProvider = FutureProvider<int>((ref) {
  ref.watch(quotationsStreamProvider); // refresh trigger
  return ref.watch(productRepositoryProvider).count();
});

/// Top selling products by quantity across all quotations.
final _topProductsProvider =
    FutureProvider<List<(String, double)>>((ref) async {
  ref.watch(quotationsStreamProvider);
  final db = ref.watch(databaseProvider);
  final items = await db.select(db.quotationItems).get();
  final totals = <String, double>{};
  for (final item in items) {
    final label = item.itemName.isEmpty ? item.itemCode : item.itemName;
    totals[label] = (totals[label] ?? 0) + item.quantity;
  }
  final sorted = totals.entries.sortedBy<num>((e) => -e.value);
  return [for (final e in sorted.take(5)) (e.key, e.value)];
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final productCount = ref.watch(_productCountProvider);
    final quotations = ref.watch(quotationsStreamProvider);
    final customers = ref.watch(customersStreamProvider);
    final currency = ref.watch(currencyProvider);

    return PageScaffold(
      title: 'Dashboard',
      subtitle: 'Business overview',
      body: ListView(
        children: [
          // ---- Stat cards ----
          Row(
            children: [
              _StatCard(
                icon: Icons.people_outline,
                label: 'Total Customers',
                value: stats.value?.customers.toString() ?? '…',
                color: const Color(0xFF1565C0),
              ),
              const SizedBox(width: 16),
              _StatCard(
                icon: Icons.chair_outlined,
                label: 'Total Products',
                value: productCount.value?.toString() ?? '…',
                color: const Color(0xFF6A1B9A),
              ),
              const SizedBox(width: 16),
              _StatCard(
                icon: Icons.description_outlined,
                label: 'Total Quotations',
                value: stats.value?.quotations.toString() ?? '…',
                color: const Color(0xFFEF6C00),
              ),
              const SizedBox(width: 16),
              _StatCard(
                icon: Icons.payments_outlined,
                label: 'Total Revenue (approved)',
                value: stats.value == null
                    ? '…'
                    : Formatters.money(stats.value!.revenue,
                        symbol: currency),
                color: const Color(0xFF2E7D32),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ---- Quick actions ----
          Card(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  const Text('Quick Actions',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => context.go('/quotations/new'),
                    icon: const Icon(Icons.note_add_outlined, size: 18),
                    label: const Text('Generate Quotation'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => showProductEditor(context, ref),
                    icon: const Icon(Icons.chair_outlined, size: 18),
                    label: const Text('Add Furniture'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => showCustomerEditor(context, ref),
                    icon:
                        const Icon(Icons.person_add_outlined, size: 18),
                    label: const Text('Add Customer'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ---- Charts ----
          quotations.when(
            loading: () => const SizedBox(
                height: 240,
                child: Center(child: CircularProgressIndicator())),
            error: (e, _) => const SizedBox.shrink(),
            data: (list) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: _MonthlyChart(
                  title: 'Monthly Quotations',
                  summaries: list,
                  countMode: true,
                  currency: currency,
                )),
                const SizedBox(width: 16),
                Expanded(
                    child: _MonthlyChart(
                  title: 'Monthly Sales (approved)',
                  summaries: list
                      .where((q) =>
                          q.quotation.status ==
                          QuotationStatus.approved)
                      .toList(),
                  countMode: false,
                  currency: currency,
                )),
                const SizedBox(width: 16),
                Expanded(child: _TopProducts(currency: currency)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- Recent lists ----
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _RecentQuotations(
                    quotations: quotations.value ?? const [],
                    currency: currency),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _LatestCustomers(
                    customers: customers.value ?? const []),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({
    required this.title,
    required this.summaries,
    required this.countMode,
    required this.currency,
  });

  final String title;
  final List<QuotationSummary> summaries;
  final bool countMode;
  final String currency;

  @override
  Widget build(BuildContext context) {
    // Last 6 months buckets.
    final now = DateTime.now();
    final months = [
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    final values = <double>[];
    for (final m in months) {
      final matching = summaries.where((q) =>
          q.quotation.quotationDate.year == m.year &&
          q.quotation.quotationDate.month == m.month);
      values.add(countMode
          ? matching.length.toDouble()
          : matching.fold<double>(0, (sum, q) => sum + q.total));
    }
    final maxY = values.isEmpty ? 1.0 : values.max;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: maxY == 0
                  ? const Center(
                      child: Text('No data yet',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13)))
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: maxY * 1.2,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem:
                                (group, groupIndex, rod, rodIndex) =>
                                    BarTooltipItem(
                              countMode
                                  ? rod.toY.toInt().toString()
                                  : Formatters.money(rod.toY,
                                      symbol: currency),
                              const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          topTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (v, meta) => Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  Formatters.monthShort
                                      .format(months[v.toInt()]),
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.textSecondary),
                                ),
                              ),
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0; i < months.length; i++)
                            BarChartGroupData(x: i, barRods: [
                              BarChartRodData(
                                toY: values[i],
                                width: 18,
                                color: AppTheme.accent,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4)),
                              ),
                            ]),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopProducts extends ConsumerWidget {
  const _TopProducts({required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = ref.watch(_topProductsProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Top Selling Furniture',
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 12),
            SizedBox(
              height: 164,
              child: top.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (list) => list.isEmpty
                    ? const Center(
                        child: Text('No sales data yet',
                            style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13)))
                    : Column(
                        children: [
                          for (final (name, qty) in list)
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(name,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 13)),
                                  ),
                                  Text('${qty.toInt()} pcs',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.accent)),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentQuotations extends StatelessWidget {
  const _RecentQuotations(
      {required this.quotations, required this.currency});

  final List<QuotationSummary> quotations;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final recent = quotations.take(6).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Recent Quotations',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                ),
                TextButton(
                  onPressed: () => context.go('/quotations'),
                  child: const Text('View all'),
                ),
              ],
            ),
            if (recent.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No quotations yet',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
              )
            else
              for (final q in recent)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () =>
                      context.go('/quotations/${q.quotation.id}'),
                  title: Text(q.quotation.quotationNumber,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text(
                      '${q.customerName} · ${Formatters.date.format(q.quotation.quotationDate)}',
                      style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(Formatters.money(q.total, symbol: currency),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5)),
                      const SizedBox(width: 8),
                      quotationStatusChip(q.quotation.status),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _LatestCustomers extends StatelessWidget {
  const _LatestCustomers({required this.customers});

  final List<Customer> customers;

  @override
  Widget build(BuildContext context) {
    final latest = customers.sortedBy((c) => c.createdAt).reversed.take(6);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Latest Customers',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                ),
                TextButton(
                  onPressed: () => context.go('/customers'),
                  child: const Text('View all'),
                ),
              ],
            ),
            if (latest.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No customers yet',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
              )
            else
              for (final c in latest)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 15,
                    backgroundColor:
                        AppTheme.accent.withValues(alpha: 0.12),
                    foregroundColor: AppTheme.accent,
                    child: Text(
                      c.customerName.isEmpty
                          ? '?'
                          : c.customerName[0].toUpperCase(),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  title: Text(c.customerName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text(
                      c.companyName.isEmpty ? c.city : c.companyName,
                      style: const TextStyle(fontSize: 12)),
                  trailing: Text(Formatters.date.format(c.createdAt),
                      style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textSecondary)),
                ),
          ],
        ),
      ),
    );
  }
}
