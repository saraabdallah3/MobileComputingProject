import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../utils/formatters.dart';
import 'common.dart';

class EquipmentCard extends StatelessWidget {
  const EquipmentCard({
    super.key,
    required this.equipment,
    required this.categoryName,
    required this.onTap,
    required this.trailing,
  });

  final Equipment equipment;
  final String categoryName;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: EquipmentImage(url: equipment.imageUrl, size: 56),
        title: Text(equipment.name),
        subtitle: Text(
          '$categoryName\n'
          '${formatMoney(equipment.pricePerDay)} / day\n'
          '${equipment.inStock ? '${equipment.availableQuantity} available' : 'Out of stock'}',
        ),
        isThreeLine: true,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
