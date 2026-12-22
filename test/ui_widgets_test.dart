import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/models/app_user.dart';
import 'package:padel_rental/models/category.dart';
import 'package:padel_rental/models/equipment.dart';
import 'package:padel_rental/models/rental.dart';
import 'package:padel_rental/screens/owner/equipment_form_screen.dart';
import 'package:padel_rental/screens/owner/report_screen.dart';
import 'package:padel_rental/screens/player/cart_screen.dart';
import 'package:padel_rental/services/cart_service.dart';
import 'package:padel_rental/services/report_service.dart';
import 'package:padel_rental/widgets/common.dart';
import 'package:padel_rental/widgets/equipment_card.dart';
import 'package:padel_rental/widgets/rental_tile.dart';

// These isolated UI tests do not exercise Firestore. Test transactions and
// deployed security rules with the Firebase Emulator.
void main() {
  setUp(cart.clear);
  tearDown(cart.clear);

  testWidgets('empty cart shows its empty state and no submit action', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const CartScreen(user: _player, onSubmitted: _noOp)),
    );

    expect(find.text('Your rental cart is empty'), findsOneWidget);
    expect(find.text('Submit rental'), findsNothing);
  });

  testWidgets('cart quantity and days update the displayed total', (
    tester,
  ) async {
    cart.add(_equipment(price: 10, available: 3));
    await tester.pumpWidget(
      _app(const CartScreen(user: _player, onSubmitted: _noOp)),
    );

    expect(find.text('10.00 EGP'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Increase').at(0));
    await tester.pump();
    expect(find.text('20.00 EGP'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Increase').at(1));
    await tester.pump();
    expect(find.text('40.00 EGP'), findsNWidgets(2));
  });

  testWidgets('equipment card displays stock and handles a tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        EquipmentCard(
          equipment: _equipment(price: 25, available: 3),
          categoryName: 'Rackets',
          onTap: () => taps++,
          trailing: const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.text('Pro Racket'), findsOneWidget);
    expect(find.textContaining('3 available'), findsOneWidget);
    await tester.tap(find.text('Pro Racket'));
    expect(taps, 1);
  });

  testWidgets('rental tile expands to show line and return details', (
    tester,
  ) async {
    await tester.pumpWidget(_app(RentalTile(rental: _returnedRental)));

    expect(find.textContaining('Returned'), findsOneWidget);
    await tester.tap(find.text('Rental of 01/02/2026'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 x Pro Racket'), findsOneWidget);
    expect(find.textContaining('Returned:'), findsOneWidget);
  });

  testWidgets('report screen shows loading then empty report sections', (
    tester,
  ) async {
    final completer = Completer<DailyReport>();
    await tester.pumpWidget(
      _app(ReportScreen(loadReport: (_) => completer.future)),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const DailyReport(rented: [], returned: []));
    await tester.pumpAndSettle();
    expect(find.text('Rentals'), findsOneWidget);
    expect(find.text('Returns'), findsOneWidget);
    expect(find.text('No transactions on this date'), findsNWidgets(2));
  });

  testWidgets('report screen shows its loading error', (tester) async {
    final completer = Completer<DailyReport>();
    await tester.pumpWidget(
      _app(ReportScreen(loadReport: (_) => completer.future)),
    );
    completer.completeError(StateError('offline'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load the report.'), findsOneWidget);
  });

  testWidgets('data stream displays loading, empty and error states', (
    tester,
  ) async {
    final controller = StreamController<List<String>>();
    addTearDown(controller.close);
    await tester.pumpWidget(
      _app(
        DataStream<List<String>>(
          stream: controller.stream,
          builder: (context, values) => values.isEmpty
              ? const EmptyState(icon: Icons.search_off, message: 'No results')
              : Text(values.join(', ')),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    controller.add([]);
    await tester.pump();
    expect(find.text('No results'), findsOneWidget);

    controller.addError(StateError('offline'));
    await tester.pump();
    expect(find.textContaining('Could not load data.'), findsOneWidget);
  });

  testWidgets('equipment form shows validation errors without saving', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const EquipmentFormScreen(
          categories: [Category(id: 'rackets', name: 'Rackets')],
        ),
      ),
    );

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('This field is required'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('Enter a price above 0'), findsOneWidget);
    expect(find.text('Enter 0 or more'), findsOneWidget);
  });
}

Widget _app(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

const AppUser _player = AppUser(
  id: 'player-1',
  name: 'Player One',
  email: 'player@example.com',
  phone: '12345678',
  birthDate: null,
  role: 'player',
);

final Rental _returnedRental = Rental(
  id: 'rental-1',
  userId: 'player-1',
  userName: 'Player One',
  userPhone: '12345678',
  lines: [
    RentalLine(
      equipmentId: 'racket-1',
      name: 'Pro Racket',
      quantity: 1,
      pricePerDay: 50,
    ),
  ],
  days: 2,
  total: 100,
  status: 'returned',
  rentedAt: DateTime(2026, 2, 1, 10),
  returnedAt: DateTime(2026, 2, 3, 10),
);

Equipment _equipment({required double price, required int available}) {
  return Equipment(
    id: 'racket-1',
    name: 'Pro Racket',
    description: 'Test equipment',
    categoryId: 'rackets',
    barcode: '123456',
    imageUrl: '',
    pricePerDay: price,
    totalQuantity: available,
    availableQuantity: available,
  );
}

void _noOp() {}
