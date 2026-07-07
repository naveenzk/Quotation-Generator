import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/product_repository.dart';
import '../../shared/widgets/common.dart';
import '../categories/categories_screen.dart';
import 'product_editor.dart';

final _searchProvider = StateProvider<String>((ref) => '');
final _categoryFilterProvider = StateProvider<int?>((ref) => null);
final _sortProvider =
    StateProvider<ProductSort>((ref) => ProductSort.nameAsc);

/// 0 = Furniture tab, 1 = Categories tab.
final _tabProvider = StateProvider<int>((ref) => 0);

final productsStreamProvider =
    StreamProvider<List<ProductDetails>>((ref) {
  return ref.watch(productRepositoryProvider).watchAll(
        search: ref.watch(_searchProvider),
        categoryId: ref.watch(_categoryFilterProvider),
        sort: ref.watch(_sortProvider),
      );
});

/// Merged catalog screen: Furniture and Categories as tabs of one screen.
/// Search/filter/sort controls live inside the table card, above the header.
class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(_tabProvider);

    return PageScaffold(
      title: 'Furniture',
      subtitle: 'Product catalog & categories',
      actions: [
        _SegTabs(
          tabs: const [
            (icon: Icons.chair_outlined, label: 'Furniture'),
            (icon: Icons.category_outlined, label: 'Categories'),
          ],
          selected: tab,
          onChanged: (i) => ref.read(_tabProvider.notifier).state = i,
        ),
      ],
      body: tab == 0 ? const _FurnitureTable() : const CategoriesPanel(),
    );
  }
}

/// Pill-style tab switcher used at the top of the merged screen.
class _SegTabs extends StatelessWidget {
  const _SegTabs({
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  final List<({IconData icon, String label})> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < tabs.length; i++)
            InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(7),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: i == selected ? colors.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                      color: i == selected
                          ? colors.border
                          : Colors.transparent),
                ),
                child: Row(
                  children: [
                    Icon(tabs[i].icon,
                        size: 15,
                        color: i == selected
                            ? colors.primary
                            : colors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      tabs[i].label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: i == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: i == selected
                            ? colors.text
                            : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FurnitureTable extends ConsumerWidget {
  const _FurnitureTable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsStreamProvider);
    final currency = ref.watch(currencyProvider);
    final categories = ref.watch(categoriesStreamProvider).value ?? [];
    final categoryFilter = ref.watch(_categoryFilterProvider);
    final sort = ref.watch(_sortProvider);
    final th = tableHeaderStyle(context);
    final list = products.value ?? const <ProductDetails>[];

    return TableCard(
      toolbar: [
        SearchField(
          hint: 'Search furniture…',
          onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
          width: 260,
        ),
        const SizedBox(width: 8),
        DropdownMenu<int?>(
          width: 190,
          initialSelection: categoryFilter,
          hintText: 'All categories',
          requestFocusOnTap: false,
          textStyle: const TextStyle(fontSize: 13),
          inputDecorationTheme: const InputDecorationTheme(
            isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            constraints: BoxConstraints(maxHeight: 40),
          ),
          dropdownMenuEntries: [
            const DropdownMenuEntry<int?>(
                value: null, label: 'All categories'),
            for (final c in categories)
              DropdownMenuEntry<int?>(value: c.id, label: c.name),
          ],
          onSelected: (v) =>
              ref.read(_categoryFilterProvider.notifier).state = v,
        ),
        const SizedBox(width: 8),
        PopupMenuButton<ProductSort>(
          tooltip: 'Sort',
          initialValue: sort,
          onSelected: (v) => ref.read(_sortProvider.notifier).state = v,
          itemBuilder: (context) => const [
            PopupMenuItem(
                value: ProductSort.nameAsc, child: Text('Name (A–Z)')),
            PopupMenuItem(
                value: ProductSort.nameDesc, child: Text('Name (Z–A)')),
            PopupMenuItem(
                value: ProductSort.priceAsc,
                child: Text('Price (low → high)')),
            PopupMenuItem(
                value: ProductSort.priceDesc,
                child: Text('Price (high → low)')),
            PopupMenuItem(value: ProductSort.newest, child: Text('Newest')),
            PopupMenuItem(
                value: ProductSort.code, child: Text('Product code')),
          ],
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.sort),
          ),
        ),
        const Spacer(),
        FilledButton.icon(
          onPressed: () => showProductEditor(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Furniture'),
        ),
      ],
      header: Row(
        children: [
          SizedBox(width: 34, child: Text('#', style: th)),
          const SizedBox(width: 44),
          Expanded(child: Text('Furniture Name', style: th)),
          Expanded(child: Text('Category', style: th)),
          Expanded(child: Text('Unit Price', style: th)),
          Expanded(child: Text('Action', style: th)),
        ],
      ),
      footerText: 'Showing ${list.length} of ${list.length} entries',
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Failed to load products: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.chair_outlined,
              title: 'No furniture found',
              message:
                  'Add products to the catalog or adjust your filters.',
              action: FilledButton.icon(
                onPressed: () => showProductEditor(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Furniture'),
              ),
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (a, b) => const Divider(height: 1),
            itemBuilder: (context, i) => _ProductRow(
                index: i, details: list[i], currency: currency),
          );
        },
      ),
    );
  }
}

class _ProductRow extends ConsumerWidget {
  const _ProductRow({
    required this.index,
    required this.details,
    required this.currency,
  });

  final int index;
  final ProductDetails details;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final p = details.product;
    return InkWell(
      onTap: () => showProductEditor(context, ref, productId: p.id),
      hoverColor: colors.surface.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            SizedBox(
                width: 34,
                child: Text('${index + 1}',
                    style: const TextStyle(fontSize: 12.5))),
            StoredImage(
              path: details.primaryImage,
              width: 36,
              height: 36,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ),
                      if (!p.isActive)
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: StatusChip(
                              label: 'Archived', color: Colors.grey),
                        ),
                    ],
                  ),
                  Text(p.productCode,
                      style: TextStyle(
                          fontSize: 11, color: colors.textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: Text(details.categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5)),
            ),
            Expanded(
              child: Text(
                Formatters.money(p.sellingPrice, symbol: currency),
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  IconButton(
                    iconSize: 17,
                    tooltip: 'Edit',
                    icon: Icon(Icons.edit_outlined, color: colors.primary),
                    onPressed: () =>
                        showProductEditor(context, ref, productId: p.id),
                  ),
                  IconButton(
                    iconSize: 17,
                    tooltip: 'Delete',
                    icon: Icon(Icons.delete_outline, color: colors.danger),
                    onPressed: () => _delete(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete product?',
      message: '"${details.product.name}" will be permanently deleted.',
    );
    if (!confirmed || !context.mounted) return;
    final result =
        await ref.read(productRepositoryProvider).delete(details.product.id);
    if (!context.mounted) return;
    result.when(
      success: (_) => showSuccess(context, 'Product deleted'),
      failure: (msg, [_]) => showError(context, msg),
    );
  }
}
