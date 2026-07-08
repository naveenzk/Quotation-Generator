import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../data/database/app_database.dart';
import '../../shared/widgets/common.dart';

final categorySearchProvider = StateProvider<String>((ref) => '');

final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final search = ref.watch(categorySearchProvider);
  return ref.watch(categoryRepositoryProvider).watchAll(search: search);
});

/// Product count per category, used for delete protection hints.
final _categoryCountsProvider =
    FutureProvider.family<int, int>((ref, categoryId) {
  ref.watch(categoriesStreamProvider); // refresh counts on change
  return ref.watch(categoryRepositoryProvider).productCount(categoryId);
});

/// Category list panel — embedded in the merged Furniture screen's
/// "Categories" tab. Same table-card layout as the Furniture tab.
class CategoriesPanel extends ConsumerWidget {
  const CategoriesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesStreamProvider);
    final th = tableHeaderStyle(context);
    final count = categories.value?.length ?? 0;

    return TableCard(
      toolbarLeading: [
        SearchField(
          hint: 'Search categories…',
          onChanged: (v) =>
              ref.read(categorySearchProvider.notifier).state = v,
          width: 260,
        ),
      ],
      toolbarActions: [
        FilledButton.icon(
          onPressed: () => showCategoryEditor(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Category'),
        ),
      ],
      header: Row(
        children: [
          SizedBox(width: 34, child: Text('#', style: th)),
          Expanded(child: Text('Category Name', style: th)),
          Expanded(child: Text('Products', style: th)),
          Expanded(child: Text('Action', style: th)),
        ],
      ),
      footerText: '$count ${count == 1 ? 'entry' : 'entries'}',
      minTableWidth: 600,
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Failed to load categories: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.category_outlined,
              title: 'No categories yet',
              message: 'Create categories to organize your furniture.',
              action: FilledButton.icon(
                onPressed: () => showCategoryEditor(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Category'),
              ),
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (a, b) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final category = list[i];
              return _CategoryRow(
                index: i,
                category: category,
                onEdit: () =>
                    showCategoryEditor(context, ref, category: category),
                onDelete: () => _delete(context, ref, category),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, Category category) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete category?',
      message:
          '"${category.name}" will be permanently deleted. Categories with '
          'products cannot be deleted.',
    );
    if (!confirmed || !context.mounted) return;
    final result =
        await ref.read(categoryRepositoryProvider).delete(category.id);
    if (!context.mounted) return;
    result.when(
      success: (_) => showSuccess(context, 'Category deleted'),
      failure: (msg, [_]) => showError(context, msg),
    );
  }
}

Future<void> showCategoryEditor(BuildContext context, WidgetRef ref,
    {Category? category}) async {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController(text: category?.name ?? '');
  final descCtrl =
      TextEditingController(text: category?.description ?? '');

  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(category == null ? 'Add Category' : 'Edit Category'),
      content: SizedBox(
        width: dialogConstraints(context, maxWidth: 420, maxHeight: 400)
            .maxWidth,
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Name *'),
                validator: (v) => Validators.required(v, 'Name'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: descCtrl,
                decoration:
                    const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
            ],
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

  if (saved != true || !context.mounted) return;

  final repo = ref.read(categoryRepositoryProvider);
  final result = category == null
      ? await repo.create(nameCtrl.text, descCtrl.text)
      : await repo.update(category.id, nameCtrl.text, descCtrl.text);
  if (!context.mounted) return;
  result.when(
    success: (_) => showSuccess(
        context, category == null ? 'Category added' : 'Category updated'),
    failure: (msg, [_]) => showError(context, msg),
  );
}

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({
    required this.index,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final count = ref.watch(_categoryCountsProvider(category.id));
    return InkWell(
      onTap: onEdit,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  if (category.description.isNotEmpty)
                    Text(category.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11, color: colors.textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text('${count.value ?? '…'} products',
                      style: const TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined,
                        size: 17, color: colors.primary),
                    tooltip: 'Edit',
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline,
                        size: 17, color: colors.danger),
                    tooltip: 'Delete',
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
