import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_exception.dart';

/// Owner-only changes to categories and equipment.
class InventoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get _equipment =>
      _db.collection('equipment');

  /// Creates a category, or renames it when [id] is given.
  Future<void> saveCategory(String name, {String? id}) async {
    final existing = await _categories.get();
    final duplicate = existing.docs.any(
      (doc) =>
          doc.id != id &&
          (doc.data()['name'] as String? ?? '').toLowerCase() ==
              name.toLowerCase(),
    );
    if (duplicate) throw const AppException('This category already exists');
    await _categories.doc(id).set({'name': name});
  }

  Future<void> addStarterCategories() async {
    final batch = _db.batch();
    for (final name in [
      'Padel Rackets',
      'Balls',
      'Shoes',
      'Bags',
      'Accessories',
    ]) {
      batch.set(_categories.doc(), {'name': name});
    }
    await batch.commit();
  }

  Future<void> deleteCategory(String id) async {
    final used = await _equipment
        .where('categoryId', isEqualTo: id)
        .limit(1)
        .get();
    if (used.docs.isNotEmpty) {
      throw const AppException(
        'Move or delete the equipment in this category first',
      );
    }
    await _categories.doc(id).delete();
  }

  /// Adds new equipment, or edits it when [id] is given.
  Future<void> saveEquipment({
    String? id,
    required String name,
    required String description,
    required String categoryId,
    required String barcode,
    required String imageUrl,
    required double pricePerDay,
    required int totalQuantity,
  }) async {
    if (barcode.isNotEmpty) {
      final same = await _equipment.where('barcode', isEqualTo: barcode).get();
      if (same.docs.any((doc) => doc.id != id)) {
        throw const AppException('Another item already uses this barcode');
      }
    }
    final data = <String, dynamic>{
      'name': name,
      'description': description,
      'categoryId': categoryId,
      'barcode': barcode,
      'imageUrl': imageUrl,
      'pricePerDay': pricePerDay,
      'totalQuantity': totalQuantity,
    };
    if (id == null) {
      await _equipment.add({...data, 'availableQuantity': totalQuantity});
      return;
    }
    // A transaction keeps the stock right if a player rents during the edit.
    final ref = _equipment.doc(id);
    await _db.runTransaction((transaction) async {
      final doc = await transaction.get(ref);
      final current = doc.data();
      if (current == null) {
        throw const AppException('This equipment no longer exists');
      }
      final rented =
          (current['totalQuantity'] as num).toInt() -
          (current['availableQuantity'] as num).toInt();
      if (totalQuantity < rented) {
        throw AppException(
          '$rented unit(s) are rented out, so the quantity cannot be lower',
        );
      }
      transaction.update(ref, {
        ...data,
        'availableQuantity': totalQuantity - rented,
      });
    });
  }

  Future<void> deleteEquipment(String id) async {
    final ref = _equipment.doc(id);
    await _db.runTransaction((transaction) async {
      final data = (await transaction.get(ref)).data();
      if (data == null) return;
      if ((data['availableQuantity'] as num) < (data['totalQuantity'] as num)) {
        throw const AppException(
          'Some units are still rented. Mark them returned first.',
        );
      }
      transaction.delete(ref);
    });
  }
}
