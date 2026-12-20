import 'package:cloud_firestore/cloud_firestore.dart';

class RentalLine {
  const RentalLine({
    required this.equipmentId,
    required this.name,
    required this.quantity,
    required this.pricePerDay,
  });

  final String equipmentId;
  final String name;
  final int quantity;
  final double pricePerDay;
}

class Rental {
  const Rental({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.lines,
    required this.days,
    required this.total,
    required this.status,
    required this.rentedAt,
    required this.returnedAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final List<RentalLine> lines;
  final int days;
  final double total;
  final String status;
  final DateTime? rentedAt;
  final DateTime? returnedAt;

  bool get isReturned => status == 'returned';

  DateTime? get dueAt => rentedAt?.add(Duration(days: days));

  int get itemCount => lines.fold(0, (units, line) => units + line.quantity);

  factory Rental.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final items = data['items'] as Map<String, dynamic>? ?? {};
    return Rental(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userPhone: data['userPhone'] as String? ?? '',
      lines: items.entries.map((entry) {
        final line = entry.value as Map<String, dynamic>;
        return RentalLine(
          equipmentId: entry.key,
          name: line['name'] as String? ?? '',
          quantity: (line['quantity'] as num?)?.toInt() ?? 0,
          pricePerDay: (line['pricePerDay'] as num?)?.toDouble() ?? 0,
        );
      }).toList(),
      days: (data['days'] as num?)?.toInt() ?? 1,
      total: (data['total'] as num?)?.toDouble() ?? 0,
      status: data['status'] as String? ?? 'rented',
      rentedAt: (data['rentedAt'] as Timestamp?)?.toDate(),
      returnedAt: (data['returnedAt'] as Timestamp?)?.toDate(),
    );
  }
}
