import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/equipment.dart';

/// Read access to categories and equipment (live updates).
class CatalogService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Category>> categories() => _db
      .collection('categories')
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(Category.fromDoc).toList());

  Stream<List<Equipment>> equipment() => _db
      .collection('equipment')
      .orderBy('name')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(Equipment.fromDoc).toList());
}
