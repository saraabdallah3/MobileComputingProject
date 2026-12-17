import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../models/equipment.dart';
import '../../services/cart_service.dart';
import '../../services/catalog_service.dart';
import '../../utils/search.dart';
import '../../widgets/common.dart';
import '../../widgets/equipment_card.dart';
import '../../widgets/voice_search_button.dart';
import '../shared/barcode_scanner_screen.dart';
import 'equipment_details_screen.dart';

/// Browse by category and search by text, voice or barcode.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _catalog = CatalogService();
  final _search = TextEditingController();
  late final Stream<List<Category>> _categories = _catalog.categories();
  late final Stream<List<Equipment>> _equipment = _catalog.equipment();
  List<Equipment> _latest = [];
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setQuery(String text) => setState(() => _search.text = text);

  void _openDetails(Equipment item, String categoryName) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            EquipmentDetailsScreen(equipment: item, categoryName: categoryName),
      ),
    );
  }

  Future<void> _scan(Map<String, String> names) async {
    final code = await BarcodeScannerScreen.scan(context);
    if (code == null || !mounted) return;
    setState(() => _categoryId = null);
    _setQuery(code);
    final matches = _latest.where((item) => item.barcode == code);
    if (matches.isEmpty) {
      showMessage(context, 'No equipment with barcode $code', isError: true);
    } else {
      final item = matches.first;
      _openDetails(item, names[item.categoryId] ?? '');
    }
  }

  void _addToCart(Equipment item) {
    final error = cart.add(item);
    showMessage(
      context,
      error ?? '${item.name} added to cart',
      isError: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DataStream<List<Category>>(
      stream: _categories,
      builder: (context, categories) {
        final names = {for (final c in categories) c.id: c.name};
        // A selected category may have been deleted by the owner.
        final selected = names.containsKey(_categoryId) ? _categoryId : null;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search equipment',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_search.text.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.clear),
                          onPressed: () => _setQuery(''),
                        ),
                      VoiceSearchButton(onText: _setQuery),
                      IconButton(
                        tooltip: 'Scan barcode',
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: () => _scan(names),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final entry in [
                    const MapEntry<String?, String>(null, 'All'),
                    ...names.entries,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: selected == entry.key,
                        onSelected: (_) =>
                            setState(() => _categoryId = entry.key),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: DataStream<List<Equipment>>(
                stream: _equipment,
                builder: (context, all) {
                  _latest = all;
                  final items = filterEquipment(
                    all,
                    query: _search.text,
                    categoryNames: names,
                    categoryId: selected,
                  );
                  if (items.isEmpty) {
                    return const EmptyState(
                      icon: Icons.search_off,
                      message: 'No equipment found',
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final category = names[item.categoryId] ?? '';
                      return EquipmentCard(
                        equipment: item,
                        categoryName: category,
                        onTap: () => _openDetails(item, category),
                        trailing: IconButton.filledTonal(
                          tooltip: 'Add to cart',
                          icon: const Icon(Icons.add_shopping_cart),
                          onPressed: item.inStock
                              ? () => _addToCart(item)
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
