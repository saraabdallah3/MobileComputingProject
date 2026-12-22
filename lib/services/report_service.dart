import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/rental.dart';
import '../utils/app_exception.dart';
import '../utils/report_dates.dart';
import '../utils/return_logic.dart';

class DailyReport {
  const DailyReport({required this.rented, required this.returned});

  /// Rentals created on the chosen date.
  final List<Rental> rented;

  /// Rentals returned on the chosen date.
  final List<Rental> returned;

  int get itemsRented => rented.fold(0, (value, r) => value + r.itemCount);
  int get itemsReturned => returned.fold(0, (value, r) => value + r.itemCount);
  double get rentalValue => rented.fold(0, (value, r) => value + r.total);
}

/// Owner-only access to rentals: returns and reports.
class ReportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _rentals =>
      _db.collection('rentals');

  Stream<List<Rental>> activeRentals() =>
      _rentals.where('status', isEqualTo: 'rented').snapshots().map((snapshot) {
        final rentals = snapshot.docs.map(Rental.fromDoc).toList();
        final now = DateTime.now();
        // The most urgent rental comes first.
        rentals.sort((a, b) => (a.dueAt ?? now).compareTo(b.dueAt ?? now));
        return rentals;
      });

  /// Puts the items back in stock and closes the rental.
  Future<void> markReturned(String rentalId) async {
    final rentalRef = _rentals.doc(rentalId);
    await _db.runTransaction((transaction) async {
      final rentalDoc = await transaction.get(rentalRef);
      if (!rentalDoc.exists) throw const AppException('Rental not found');
      final rental = Rental.fromDoc(rentalDoc);
      if (rental.isReturned) {
        throw const AppException('This rental was already returned');
      }
      if (!canReturnRental(rental.status)) {
        throw const AppException('This rental is not active');
      }
      // All reads first, then all writes.
      final stock = <DocumentReference<Map<String, dynamic>>, int>{};
      for (final line in rental.lines) {
        final ref = _db.collection('equipment').doc(line.equipmentId);
        final data = (await transaction.get(ref)).data();
        if (data == null) {
          throw const AppException(
            'Equipment not found; cannot complete the return',
          );
        }
        final total = (data['totalQuantity'] as num).toInt();
        final available = (data['availableQuantity'] as num).toInt();
        stock[ref] = restoredAvailableQuantity(
          availableQuantity: available,
          returnedQuantity: line.quantity,
          totalQuantity: total,
        );
      }
      stock.forEach((ref, quantity) {
        transaction.update(ref, {'availableQuantity': quantity});
      });
      transaction.update(rentalRef, {
        'status': 'returned',
        'returnedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<DailyReport> dailyReport(DateTime date) async {
    final range = reportDateRange(date);

    Future<List<Rental>> between(String field) async {
      final snapshot = await _rentals
          .where(field, isGreaterThanOrEqualTo: Timestamp.fromDate(range.start))
          .where(field, isLessThan: Timestamp.fromDate(range.end))
          .orderBy(field)
          .get();
      return snapshot.docs.map(Rental.fromDoc).toList();
    }

    final results = await Future.wait([
      between('rentedAt'),
      between('returnedAt'),
    ]);
    return DailyReport(rented: results[0], returned: results[1]);
  }
}
