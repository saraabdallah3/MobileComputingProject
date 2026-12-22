import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/utils/report_dates.dart';
import 'package:padel_rental/utils/return_logic.dart';

void main() {
  group('Report date range', () {
    test('includes start and excludes the next midnight', () {
      final range = reportDateRange(DateTime(2026, 12, 15, 17, 30));

      expect(range.start, DateTime(2026, 12, 15));
      expect(range.end, DateTime(2026, 12, 16));
      expect(range.contains(range.start), isTrue);
      expect(
        range.contains(range.end.subtract(const Duration(microseconds: 1))),
        isTrue,
      );
      expect(range.contains(range.end), isFalse);
    });

    test('rolls over month and year boundaries', () {
      final monthEnd = reportDateRange(DateTime(2026, 1, 31));
      expect(monthEnd.end, DateTime(2026, 2, 1));

      final yearEnd = reportDateRange(DateTime(2026, 12, 31));
      expect(yearEnd.end, DateTime(2027, 1, 1));
    });

    test('uses the next calendar date for leap day', () {
      final leapDay = reportDateRange(DateTime(2024, 2, 29));
      expect(leapDay.start, DateTime(2024, 2, 29));
      expect(leapDay.end, DateTime(2024, 3, 1));
    });

    test(
      'keeps local midnight boundaries on daylight-saving transition dates',
      () {
        for (final date in [DateTime(2026, 3, 29), DateTime(2026, 10, 25)]) {
          final range = reportDateRange(date);
          expect(range.start, date);
          expect(range.end, DateTime(date.year, date.month, date.day + 1));
        }
      },
    );
  });

  group('Return logic', () {
    test('only rented rentals can be returned', () {
      expect(canReturnRental('rented'), isTrue);
      expect(canReturnRental('returned'), isFalse);
      expect(canReturnRental('cancelled'), isFalse);
    });

    test('restores stock up to total quantity', () {
      expect(
        restoredAvailableQuantity(
          availableQuantity: 1,
          returnedQuantity: 2,
          totalQuantity: 5,
        ),
        3,
      );
      expect(
        restoredAvailableQuantity(
          availableQuantity: 4,
          returnedQuantity: 3,
          totalQuantity: 5,
        ),
        5,
      );
      expect(
        restoredAvailableQuantity(
          availableQuantity: 5,
          returnedQuantity: 1,
          totalQuantity: 5,
        ),
        5,
      );
    });

    test('rejects invalid stock values instead of hiding corruption', () {
      expect(
        () => restoredAvailableQuantity(
          availableQuantity: -1,
          returnedQuantity: 1,
          totalQuantity: 5,
        ),
        throwsArgumentError,
      );
      expect(
        () => restoredAvailableQuantity(
          availableQuantity: 1,
          returnedQuantity: -1,
          totalQuantity: 5,
        ),
        throwsArgumentError,
      );
      expect(
        () => restoredAvailableQuantity(
          availableQuantity: 1,
          returnedQuantity: 1,
          totalQuantity: -1,
        ),
        throwsArgumentError,
      );
    });
  });
}
