import '../models/equipment.dart';

/// True when every word of [query] appears in one of the [fields].
/// Punctuation is ignored because voice recognition often adds it.
bool matchesQuery(String query, List<String> fields) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'[\s.,!?;:]+'))
      .where((word) => word.isNotEmpty);
  final text = fields.join(' ').toLowerCase();
  return words.every(text.contains);
}

List<Equipment> filterEquipment(
  Iterable<Equipment> equipment, {
  required String query,
  required Map<String, String> categoryNames,
  String? categoryId,
}) {
  return equipment.where((item) {
    if (categoryId != null && item.categoryId != categoryId) return false;
    return matchesQuery(query, [
      item.name,
      item.description,
      item.barcode,
      categoryNames[item.categoryId] ?? '',
    ]);
  }).toList();
}
