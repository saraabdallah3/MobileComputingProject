import 'package:flutter/material.dart';

import '../../models/rental.dart';
import '../../services/report_service.dart';
import '../../widgets/common.dart';
import '../../widgets/rental_tile.dart';

/// Active rentals waiting to be returned.
class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  final _service = ReportService();
  late final Stream<List<Rental>> _active = _service.activeRentals();
  final Set<String> _busy = {};

  Future<void> _markReturned(Rental rental) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Confirm return',
      message: 'Did ${rental.userName} return all ${rental.itemCount} item(s)?',
      confirmLabel: 'Returned',
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy.add(rental.id));
    try {
      await _service.markReturned(rental.id);
      if (mounted) showMessage(context, 'Return recorded');
    } catch (error) {
      if (mounted) showMessage(context, '$error', isError: true);
    } finally {
      if (mounted) setState(() => _busy.remove(rental.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DataStream<List<Rental>>(
      stream: _active,
      builder: (context, rentals) {
        if (rentals.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_turned_in,
            message: 'Nothing is rented out right now',
          );
        }
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final rental in rentals)
              RentalTile(
                key: ValueKey(rental.id),
                rental: rental,
                showCustomer: true,
                action: FilledButton.icon(
                  onPressed: _busy.contains(rental.id)
                      ? null
                      : () => _markReturned(rental),
                  icon: const Icon(Icons.assignment_return),
                  label: const Text('Mark returned'),
                ),
              ),
          ],
        );
      },
    );
  }
}
