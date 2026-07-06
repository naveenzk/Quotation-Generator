import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/product_repository.dart';
import '../../shared/widgets/common.dart';
import '../categories/categories_screen.dart' show categoriesStreamProvider;
import 'product_editor.dart';

final _searchProvider = StateProvider<String>((ref) => '');
final _categoryFilterProvider = StateProvider<int?>((ref) => null);
final _sortProvider =
    StateProvider<ProductSort>((ref) => ProductSort.nameAsc);

final productsStreamProvider =
    StreamProvider<List<ProductDetails>>((ref) {
  return ref.watch(productRepositoryProvider).watchAll(
        search: ref.watch(_searchProvider),
        categoryId: ref.watch(_categoryFilterProvider),
        sort: ref.watch(_sortProvider),
      );
});

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsStreamProvider);
    final categories = ref.watch(categoriesStreamProvider).value ?? [];
    final categoryFilter = ref.watch(_categoryFilterProvider);
    final sort = ref.watch(_sortProvider);
    final currency = ref.watch(currencyProvider);

    return PageScaffold(
      title: 'Furniture',
      subtitle: 'Product catalog',
      actions: [
        SearchField(
          hint: 'Search products…',
          onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
          width: 260,
        ),
        const SizedBox(width: 12),
        DropdownMenu<int?>(
          width: 190,
          initialSelection: categoryFilter,
          hintText: 'All categories',
          requestFocusOnTap: false,
          inputDecorationTheme: const InputDecorationTheme(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12),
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
        const SizedBox(width: 12),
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
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: () => showProductEditor(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Furniture'),
        ),
      ],
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load products: $e')),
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
          return GridView.builder(
            gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 270,
              mainAxisExtent: 320,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: list.length,
            itemBuilder: (context, i) =>
                _ProductCard(details: list[i], currency: currency),
          );
        },
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  const _ProductCard({required this.details, required this.currency});

  final ProductDetails details;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = details.product;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showProductEditor(context, ref, productId: p.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                StoredImage(
                  path: details.primaryImage,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                if (!p.isActive)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: StatusChip(
                        label: 'Archived',
                        color: Colors.grey.shade700),
                  ),
                if (details.images.length > 1)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${details.images.length} photos',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11)),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text('${p.productCode}  ·  ${details.categoryName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary)),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            Formatters.money(p.sellingPrice,
                                symbol: currency),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppTheme.accent),
                          ),
                        ),
                        _CardMenu(details: details),
                      ],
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

class _CardMenu extends ConsumerWidget {
  const _CardMenu({required this.details});

  final ProductDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Actions',
      iconSize: 20,
      onSelected: (action) async {
        final repo = ref.read(productRepositoryProvider);
        switch (action) {
          case 'edit':
            await showProductEditor(context, ref,
                productId: details.product.id);
          case 'duplicate':
            final result = await repo.duplicate(details.product.id);
            if (!context.mounted) return;
            result.when(
              success: (p) =>
                  showSuccess(context, 'Duplicated as ${p.productCode}'),
              failure: (msg, [_]) => showError(context, msg),
            );
          case 'delete':
            final confirmed = await confirmDialog(
              context,
              title: 'Delete product?',
              message:
                  '"${details.product.name}" will be permanently deleted.',
            );
            if (!confirmed || !context.mounted) return;
            final result = await repo.delete(details.product.id);
            if (!context.mounted) return;
            result.when(
              success: (_) => showSuccess(context, 'Product deleted'),
              failure: (msg, [_]) => showError(context, msg),
            );
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );
  }
}
