import 'package:flutter/material.dart';

import '../../models/equipment.dart';
import '../../services/cart_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

class EquipmentDetailsScreen extends StatefulWidget {
  const EquipmentDetailsScreen({
    super.key,
    required this.equipment,
    required this.categoryName,
  });

  final Equipment equipment;
  final String categoryName;

  @override
  State<EquipmentDetailsScreen> createState() => _EquipmentDetailsScreenState();
}

class _EquipmentDetailsScreenState extends State<EquipmentDetailsScreen> {
  int _quantity = 1;

  void _add() {
    final error = cart.add(widget.equipment, _quantity);
    showMessage(
      context,
      error ?? '${widget.equipment.name} added to cart',
      isError: error != null,
    );
    if (error == null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.equipment;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: EquipmentImage(url: item.imageUrl, size: 220)),
          const SizedBox(height: 16),
          Text(item.name, style: text.headlineSmall),
          Text(widget.categoryName, style: text.labelLarge),
          const SizedBox(height: 8),
          Text(
            '${formatMoney(item.pricePerDay)} / day',
            style: text.titleLarge,
          ),
          Text(
            item.inStock
                ? '${item.availableQuantity} available'
                : 'Out of stock',
          ),
          if (item.barcode.isNotEmpty) Text('Barcode: ${item.barcode}'),
          const SizedBox(height: 12),
          Text(item.description),
          const SizedBox(height: 24),
          if (item.inStock) ...[
            Center(
              child: QuantityStepper(
                value: _quantity,
                max: item.availableQuantity,
                onChanged: (value) => setState(() => _quantity = value),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to rental cart'),
            ),
          ],
        ],
      ),
    );
  }
}
