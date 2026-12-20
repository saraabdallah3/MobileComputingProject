import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/equipment.dart';
import '../models/rental.dart';
import '../utils/app_exception.dart';
import '../utils/pricing.dart';

/// The cart no longer matches the database.
class CartOutdatedException extends AppException {
  const CartOutdatedException(super.message, this.equipmentId, this.latest);

  final String equipmentId;
  final Equipment? latest;
}

class RentalService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Creates the rental and lowers the stock in one transaction, so two
  /// players can never rent the same last item.
  Future<void> submit({
    required AppUser user,
    required List<CartItem> items,
    required int days,
  }) async {
    if (items.isEmpty) throw const AppException('Your cart is empty');
    final rentalRef = _db.collection('rentals').doc();

    await _db.runTransaction((transaction) async {
      // Firestore requires all reads before the first write.
      final latest = <Equipment>[];
      for (final item in items) {
        final id = item.equipment.id;
        final doc = await transaction.get(_db.collection('equipment').doc(id));
        if (!doc.exists) {
          throw CartOutdatedException(
            '${item.equipment.name} was removed. Review your cart.',
            id,
            null,
          );
        }
        final equipment = Equipment.fromDoc(doc);
        if (equipment.availableQuantity < item.quantity) {
          throw CartOutdatedException(
            'Only ${equipment.availableQuantity} of ${equipment.name} left. '
            'Review your cart.',
            id,
            equipment,
          );
        }
        if (equipment.pricePerDay != item.equipment.pricePerDay) {
          throw CartOutdatedException(
            'The price of ${equipment.name} changed. Review your cart.',
            id,
            equipment,
          );
        }
        latest.add(equipment);
      }

      for (var i = 0; i < items.length; i++) {
        transaction.update(_db.collection('equipment').doc(latest[i].id), {
          'availableQuantity': latest[i].availableQuantity - items[i].quantity,
          'lastRentalId': rentalRef.id,
        });
      }

      transaction.set(rentalRef, {
        'userId': user.id,
        'userName': user.name,
        'userPhone': user.phone,
        'items': {
          for (final item in items)
            item.equipment.id: {
              'name': item.equipment.name,
              'quantity': item.quantity,
              'pricePerDay': item.equipment.pricePerDay,
            },
        },
        'days': days,
        'total': sumMoney(items.map((item) => item.total(days))),
        'status': 'rented',
        'rentedAt': FieldValue.serverTimestamp(),
        'returnedAt': null,
      });
    });
  }

  /// Sorted on the device so Firestore needs no composite index.
  Stream<List<Rental>> myRentals(String userId) => _db
      .collection('rentals')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) {
        final rentals = snapshot.docs.map(Rental.fromDoc).toList();
        final now = DateTime.now();
        rentals.sort(
          (a, b) => (b.rentedAt ?? now).compareTo(a.rentedAt ?? now),
        );
        return rentals;
      });
}
