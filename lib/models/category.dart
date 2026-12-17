import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  const Category({required this.id, required this.name});

  final String id;
  final String name;

  factory Category.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Category(id: doc.id, name: doc.data()?['name'] as String? ?? '');
  }
}
