import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../services/catalog_service.dart';
import '../../services/inventory_service.dart';
import '../../widgets/common.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _inventory = InventoryService();
  late final Stream<List<Category>> _categories = CatalogService().categories();

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) showMessage(context, '$error', isError: true);
    }
  }

  Future<void> _edit([Category? category]) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _CategoryDialog(initialName: category?.name),
    );
    if (name == null || name.isEmpty) return;
    await _run(() => _inventory.saveCategory(name, id: category?.id));
  }

  Future<void> _delete(Category category) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete category?',
      message: category.name,
      confirmLabel: 'Delete',
    );
    if (confirmed) await _run(() => _inventory.deleteCategory(category.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _edit,
        icon: const Icon(Icons.add),
        label: const Text('Category'),
      ),
      body: DataStream<List<Category>>(
        stream: _categories,
        builder: (context, categories) {
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No categories yet'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _run(_inventory.addStarterCategories),
                    child: const Text('Add starter categories'),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final category in categories)
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(category.name),
                  onTap: () => _edit(category),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(category),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.initialName});

  final String? initialName;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final _name = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initialName == null ? 'New category' : 'Rename category',
      ),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Name'),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
