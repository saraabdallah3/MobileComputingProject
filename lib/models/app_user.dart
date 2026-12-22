import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.id,
    this.docId,
    required this.name,
    required this.email,
    required this.phone,
    required this.birthDate,
    required this.role,
  });

  final String id;
  final String? docId;
  final String name;
  final String email;
  final String phone;
  final DateTime? birthDate;
  final String role;

  bool get isOwner => role == 'owner';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawUid = data['uid'];
    final authUid = rawUid is String ? rawUid.trim() : '';
    return AppUser(
      id: authUid.isNotEmpty ? authUid : doc.id,
      docId: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      birthDate: (data['birthDate'] as Timestamp?)?.toDate(),
      role: data['role'] as String? ?? 'player',
    );
  }
}
