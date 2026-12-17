import 'package:cloud_firestore/cloud_firestore.dart';

class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.barcode,
    required this.imageUrl,
    required this.pricePerDay,
    required this.totalQuantity,
    required this.availableQuantity,
  });

  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String barcode;
  final String imageUrl;
  final double pricePerDay;
  final int totalQuantity;
  final int availableQuantity;

  bool get inStock => availableQuantity > 0;

  /// Units that are currently with players.
  int get rentedQuantity => totalQuantity - availableQuantity;

  factory Equipment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Equipment(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      barcode: data['barcode'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      pricePerDay: (data['pricePerDay'] as num?)?.toDouble() ?? 0,
      totalQuantity: (data['totalQuantity'] as num?)?.toInt() ?? 0,
      availableQuantity: (data['availableQuantity'] as num?)?.toInt() ?? 0,
    );
  }
}
