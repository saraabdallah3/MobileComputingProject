import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/equipment.dart';
import '../utils/pricing.dart';

/// The rental cart. Widgets listen to it and rebuild when it changes.
class CartService extends ChangeNotifier {
  /// Must match the limit in firestore.rules.
  static const maxDifferentItems = 8;
  static const maxDays = 30;

  final Map<String, CartItem> _items = {};
  int _days = 1;

  List<CartItem> get items => List.unmodifiable(_items.values);
  int get days => _days;
  bool get isEmpty => _items.isEmpty;
  int get count =>
      _items.values.fold(0, (units, item) => units + item.quantity);
  double get total => sumMoney(_items.values.map((item) => item.total(_days)));

  /// Returns null on success, otherwise the reason it was refused.
  String? add(Equipment equipment, [int quantity = 1]) {
    final current = _items[equipment.id]?.quantity ?? 0;
    if (current == 0 && _items.length >= maxDifferentItems) {
      return 'A rental can hold $maxDifferentItems different items at most';
    }
    if (quantity < 1) return 'Quantity must be at least 1';
    if (!equipment.pricePerDay.isFinite || equipment.pricePerDay <= 0) {
      return 'This item has an invalid price';
    }
    if (current + quantity > equipment.availableQuantity) {
      return 'Only ${equipment.availableQuantity} available';
    }
    _items[equipment.id] = CartItem(
      equipment: equipment,
      quantity: current + quantity,
    );
    notifyListeners();
    return null;
  }

  void setQuantity(String id, int quantity) {
    final item = _items[id];
    if (item == null) return;
    if (quantity < 1 || quantity > item.equipment.availableQuantity) return;
    _items[id] = CartItem(equipment: item.equipment, quantity: quantity);
    notifyListeners();
  }

  void setDays(int days) {
    _days = days.clamp(1, maxDays);
    notifyListeners();
  }

  void remove(String id) {
    if (_items.remove(id) != null) notifyListeners();
  }

  /// Updates a line after its price or stock changed on the server.
  void refresh(String id, Equipment? latest) {
    final item = _items[id];
    if (item == null) return;
    if (latest == null ||
        !latest.inStock ||
        !latest.pricePerDay.isFinite ||
        latest.pricePerDay <= 0) {
      _items.remove(id);
    } else {
      _items[id] = CartItem(
        equipment: latest,
        quantity: item.quantity.clamp(1, latest.availableQuantity),
      );
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _days = 1;
    notifyListeners();
  }
}

/// One cart shared by all player screens.
final cart = CartService();
