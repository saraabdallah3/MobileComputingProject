import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/cart_item.dart';
import '../../services/cart_service.dart';
import '../../services/rental_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.user, required this.onSubmitted});

  final AppUser user;
  final VoidCallback onSubmitted;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _busy = false;

  Future<void> _submit() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Submit rental?',
      message:
          '${cart.count} item(s) for ${cart.days} day(s)\n'
          'Total: ${formatMoney(cart.total)}',
      confirmLabel: 'Submit',
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await RentalService().submit(
        user: widget.user,
        items: cart.items,
        days: cart.days,
      );
      cart.clear();
      if (!mounted) return;
      showMessage(context, 'Rental submitted');
      widget.onSubmitted();
    } on CartOutdatedException catch (error) {
      cart.refresh(error.equipmentId, error.latest);
      if (mounted) showMessage(context, error.message, isError: true);
    } catch (error) {
      if (mounted) {
        showMessage(context, 'Could not submit: $error', isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _line(CartItem item) {
    final equipment = item.equipment;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: EquipmentImage(url: equipment.imageUrl, size: 48),
              title: Text(equipment.name),
              subtitle: Text(
                '${formatMoney(equipment.pricePerDay)} x ${item.quantity} x '
                '${cart.days} day(s)',
              ),
              trailing: IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline),
                onPressed: _busy ? null : () => cart.remove(equipment.id),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                QuantityStepper(
                  value: item.quantity,
                  max: equipment.availableQuantity,
                  onChanged: (value) {
                    if (!_busy) cart.setQuantity(equipment.id, value);
                  },
                ),
                Text(
                  formatMoney(item.total(cart.days)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        if (cart.isEmpty) {
          return const EmptyState(
            icon: Icons.shopping_cart_outlined,
            message: 'Your rental cart is empty',
          );
        }
        final text = Theme.of(context).textTheme;
        return Column(
          children: [
            Expanded(child: ListView(children: cart.items.map(_line).toList())),
            Material(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Rental days'),
                        QuantityStepper(
                          value: cart.days,
                          max: CartService.maxDays,
                          onChanged: (value) {
                            if (!_busy) cart.setDays(value);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: text.titleLarge),
                        Text(formatMoney(cart.total), style: text.titleLarge),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(_busy ? 'Submitting...' : 'Submit rental'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
