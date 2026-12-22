import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../models/equipment.dart';
import '../../services/catalog_service.dart';
import '../../services/inventory_service.dart';
import '../../widgets/common.dart';
import '../../widgets/equipment_card.dart';
import 'equipment_form_screen.dart';

class EquipmentListScreen extends StatefulWidget {
  const EquipmentListScreen({super.key});

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  final _catalog = CatalogService();
  late final Stream<List<Category>> _categories = _catalog.categories();
  late final Stream<List<Equipment>> _equipment = _catalog.equipment();

  void _openForm(List<Category> categories, [Equipment? equipment]) {
    if (categories.isEmpty) {
      showMessage(context, 'Create a category first', isError: true);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            EquipmentFormScreen(categories: categories, equipment: equipment),
      ),
    );
  }

  Future<void> _delete(Equipment equipment) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete equipment?',
      message: equipment.name,
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    try {
      await InventoryService().deleteEquipment(equipment.id);
    } catch (error) {
      if (mounted) showMessage(context, '$error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DataStream<List<Category>>(
      stream: _categories,
      builder: (context, categories) {
        final names = {for (final c in categories) c.id: c.name};
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(categories),
            icon: const Icon(Icons.add),
            label: const Text('Equipment'),
          ),
          body: DataStream<List<Equipment>>(
            stream: _equipment,
            builder: (context, items) {
              if (items.isEmpty) {
                return const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: 'No equipment yet. Tap + to add some.',
                );
              }
              return ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 96),
                children: [
                  for (final item in items)
                    EquipmentCard(
                      equipment: item,
                      categoryName: names[item.categoryId] ?? '',
                      onTap: () => _openForm(categories, item),
                      trailing: IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(item),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
