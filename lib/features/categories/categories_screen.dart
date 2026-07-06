import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/config/providers.dart';
import '../../core/utils/validators.dart';
import '../../data/database/app_database.dart';
import '../../shared/widgets/common.dart';

final _searchProvider = StateProvider<String>((ref) => '');

final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final search = ref.watch(_searchProvider);
  return ref.watch(categoryRepositoryProvider).watchAll(search: search);
});

/// Product count per category, used for delete protection hints.
final _categoryCountsProvider =
    FutureProvider.family<int, int>((ref, categoryId) {
  ref.watch(categoriesStreamProvider); // refresh counts on change
  return ref.watch(categoryRepositoryProvider).productCount(categoryId);
});

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesStreamProvider);

    return PageScaffold(
      title: 'Categories',
      subtitle: 'Organize your furniture catalog',
      actions: [
        SearchField(
          hint: 'Search categories…',
          onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: () => _showEditor(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Category'),
        ),
      ],
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load categories: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.category_outlined,
              title: 'No categories yet',
              message: 'Create categories to organize your furniture.',
              action: FilledButton.icon(
                onPressed: () => _showEditor(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Category'),
              ),
            );
          }
          return Card(
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (a, b) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final category = list[i];
                return _CategoryTile(
                  category: category,
                  onEdit: () =>
                      _showEditor(context, ref, category: category),
                  onDelete: () => _delete(context, ref, category),
                );
              },
            ),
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

  Future<void> _showEditor(BuildContext context, WidgetRef ref,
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
          width: 420,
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
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(_categoryCountsProvider(category.id));
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: const Icon(Icons.category_outlined, size: 20),
      title: Text(category.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      subtitle: category.description.isEmpty
          ? null
          : Text(category.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(
            label: Text('${count.value ?? '…'} products',
                style: const TextStyle(fontSize: 11)),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            tooltip: 'Edit',
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18),
            tooltip: 'Delete',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
