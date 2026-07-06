import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/common.dart';
import '../products/product_editor.dart';
import '../quotations/quotation_shared.dart';

/// One global search hit.
class SearchHit {
  const SearchHit({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.entityId,
    this.imagePath,
  });

  final String type; // customer | product | quotation
  final String title;
  final String subtitle;
  final IconData icon;
  final int? entityId;
  final String? imagePath;
}

final _queryProvider = StateProvider<String>((ref) => '');

final _resultsProvider = FutureProvider<List<SearchHit>>((ref) async {
  final query = ref.watch(_queryProvider).trim();
  if (query.length < 2) return const [];

  final hits = <SearchHit>[];

  final customers = await ref
      .read(customerRepositoryProvider)
      .watchAll(search: query)
      .first;
  hits.addAll(customers.take(5).map((c) => SearchHit(
        type: 'customer',
        title: c.customerName,
        subtitle: [c.companyName, c.phone, c.city]
            .where((s) => s.isNotEmpty)
            .join(' · '),
        icon: Icons.person_outline,
        entityId: c.id,
      )));

  final products = await ref
      .read(productRepositoryProvider)
      .watchAll(search: query)
      .first;
  hits.addAll(products.take(5).map((p) => SearchHit(
        type: 'product',
        title: p.product.name,
        subtitle: '${p.product.productCode} · ${p.categoryName}',
        icon: Icons.chair_outlined,
        entityId: p.product.id,
        imagePath: p.primaryImage,
      )));

  final quotations = await ref
      .read(quotationRepositoryProvider)
      .watchAll(search: query)
      .first;
  hits.addAll(quotations.take(5).map((q) => SearchHit(
        type: 'quotation',
        title: q.quotation.quotationNumber,
        subtitle:
            '${q.customerName} · ${Formatters.date.format(q.quotation.quotationDate)} · ${quotationStatusLabel(q.quotation.status)}',
        icon: Icons.description_outlined,
        entityId: q.quotation.id,
      )));

  return hits;
});

/// Opens the global search dialog.
void showGlobalSearch(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => const Dialog(
      alignment: Alignment.topCenter,
      insetPadding: EdgeInsets.only(top: 80),
      child: SizedBox(width: 560, child: _GlobalSearchPanel()),
    ),
  );
}

class _GlobalSearchPanel extends ConsumerStatefulWidget {
  const _GlobalSearchPanel();

  @override
  ConsumerState<_GlobalSearchPanel> createState() =>
      _GlobalSearchPanelState();
}

class _GlobalSearchPanelState extends ConsumerState<_GlobalSearchPanel> {
  @override
  void initState() {
    super.initState();
    // Clear the previous query when reopened.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(_queryProvider.notifier).state = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(_resultsProvider);
    final query = ref.watch(_queryProvider);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 480),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              autofocus: true,
              onChanged: (v) =>
                  ref.read(_queryProvider.notifier).state = v,
              decoration: const InputDecoration(
                hintText: 'Search customers, products, quotations…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Flexible(
            child: results.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Search failed: $e'),
              ),
              data: (hits) {
                if (query.trim().length < 2) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Type at least 2 characters to search',
                        style:
                            TextStyle(color: AppTheme.textSecondary)),
                  );
                }
                if (hits.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No results found',
                        style:
                            TextStyle(color: AppTheme.textSecondary)),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: hits.length,
                  itemBuilder: (context, i) {
                    final hit = hits[i];
                    return ListTile(
                      leading: hit.imagePath != null
                          ? StoredImage(
                              path: hit.imagePath,
                              width: 36,
                              height: 36,
                              borderRadius: BorderRadius.circular(6))
                          : Icon(hit.icon,
                              color: AppTheme.textSecondary),
                      title: Text(hit.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5)),
                      subtitle: Text(hit.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                      trailing: Text(hit.type,
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary)),
                      onTap: () => _open(context, hit),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, SearchHit hit) {
    Navigator.of(context).pop();
    switch (hit.type) {
      case 'customer':
        context.go('/customers');
      case 'product':
        // Open the product editor directly.
        showProductEditor(context, ref, productId: hit.entityId);
      case 'quotation':
        context.go('/quotations/${hit.entityId}');
    }
  }
}
