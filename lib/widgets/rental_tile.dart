import 'package:flutter/material.dart';

import '../models/rental.dart';
import '../utils/formatters.dart';

/// Expandable summary of one rental, used by players and the owner.
class RentalTile extends StatelessWidget {
  const RentalTile({
    super.key,
    required this.rental,
    this.showCustomer = false,
    this.action,
  });

  final Rental rental;
  final bool showCustomer;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final title = showCustomer
        ? rental.userName
        : 'Rental of ${formatDate(rental.rentedAt)}';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ExpansionTile(
        shape: const Border(),
        leading: Icon(
          rental.isReturned ? Icons.assignment_turned_in : Icons.schedule,
        ),
        title: Text(title),
        subtitle: Text(
          '${rental.itemCount} item(s), ${formatMoney(rental.total)} - '
          '${rental.isReturned ? 'Returned' : 'Rented'}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showCustomer) Text('Phone: ${rental.userPhone}'),
          Text('Rented: ${formatDateTime(rental.rentedAt)}'),
          Text('Duration: ${rental.days} day(s)'),
          Text('Due: ${formatDateTime(rental.dueAt)}'),
          if (rental.isReturned)
            Text('Returned: ${formatDateTime(rental.returnedAt)}'),
          const Divider(),
          for (final line in rental.lines)
            Text(
              '${line.quantity} x ${line.name} '
              '(${formatMoney(line.pricePerDay)} / day)',
            ),
          if (action != null)
            Align(alignment: Alignment.centerRight, child: action),
        ],
      ),
    );
  }
}
