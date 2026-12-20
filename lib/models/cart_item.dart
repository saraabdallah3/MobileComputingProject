import '../utils/pricing.dart';
import 'equipment.dart';

class CartItem {
  const CartItem({required this.equipment, required this.quantity});

  final Equipment equipment;
  final int quantity;

  double total(int days) => lineTotal(equipment.pricePerDay, quantity, days);
}
