import 'package:flutter/material.dart';
import 'package:flutter_booking_app/main.dart';
import 'package:flutter_booking_app/state/booking_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('books a haircut from start to finish', (tester) async {
    final store = BookingStore(clock: () => DateTime(2026, 3, 2, 8));
    await tester.pumpWidget(BookingApp(store: store));

    await tester.tap(find.text('Haircut'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a time'), findsOneWidget);

    await tester.ensureVisible(find.text('09:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('09:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Sam Reed');
    await tester.enterText(find.byType(TextFormField).at(1), '555 000 0000');
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();

    expect(find.text("You're booked"), findsOneWidget);
    expect(store.upcoming.single.customerName, 'Sam Reed');
  });
}
