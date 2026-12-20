import 'package:flutter/material.dart';

import '../../models/rental.dart';
import '../../services/rental_service.dart';
import '../../widgets/common.dart';
import '../../widgets/rental_tile.dart';

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key, required this.userId});

  final String userId;

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  late final Stream<List<Rental>> _rentals = RentalService().myRentals(
    widget.userId,
  );

  @override
  Widget build(BuildContext context) {
    return DataStream<List<Rental>>(
      stream: _rentals,
      builder: (context, rentals) {
        if (rentals.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long,
            message: 'No rentals yet',
          );
        }
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final r in rentals) RentalTile(key: ValueKey(r.id), rental: r),
          ],
        );
      },
    );
  }
}
