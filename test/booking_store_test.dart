import 'package:flutter_booking_app/data/catalog.dart';
import 'package:flutter_booking_app/state/booking_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A Monday.
  final monday = DateTime(2026, 3, 2);
  final haircut = services.firstWhere((s) => s.id == 'haircut');
  final facial = services.firstWhere((s) => s.id == 'facial');
  final alex = professionals.firstWhere((p) => p.id == 'alex');
  final bia = professionals.firstWhere((p) => p.id == 'bia');
  final carla = professionals.firstWhere((p) => p.id == 'carla');

  late DateTime now;
  late BookingStore store;

  setUp(() {
    now = DateTime(2026, 3, 2, 8);
    store = BookingStore(clock: () => now);
  });

  DateTime at(int hour, [int minute = 0]) =>
      DateTime(monday.year, monday.month, monday.day, hour, minute);

  void bookAt(DateTime start) => store.book(
        service: haircut,
        professional: alex,
        start: start,
        customerName: 'Sam',
        phone: '5550000000',
      );

  group('slots', () {
    test('respect opening hours and the break', () {
      final slots =
          store.slotsFor(day: monday, service: haircut, professional: alex);

      expect(slots.length, 16);
      expect(slots.first, at(9));
      expect(slots.last, at(17, 30));
      expect(slots, isNot(contains(at(12))));
    });

    test('long services never cross the break or closing time', () {
      final slots =
          store.slotsFor(day: monday, service: facial, professional: carla);

      expect(slots.length, 14);
      expect(slots, isNot(contains(at(11, 30))));
      expect(slots.last, at(17));
    });

    test('skip times in the past', () {
      now = at(10, 15);
      final slots =
          store.slotsFor(day: monday, service: haircut, professional: alex);

      expect(slots.first, at(10, 30));
    });

    test('are empty on Sunday', () {
      final slots = store.slotsFor(
        day: DateTime(2026, 3, 8),
        service: haircut,
        professional: alex,
      );

      expect(slots, isEmpty);
    });

    test('are empty when the professional does not offer the service', () {
      final slots =
          store.slotsFor(day: monday, service: facial, professional: alex);

      expect(slots, isEmpty);
    });
  });

  group('bookings', () {
    test('block the time only for the same professional', () {
      bookAt(at(9));

      expect(
        store.slotsFor(day: monday, service: haircut, professional: alex),
        isNot(contains(at(9))),
      );
      expect(
        store.slotsFor(day: monday, service: haircut, professional: bia),
        contains(at(9)),
      );
    });

    test('cannot be doubled', () {
      bookAt(at(9));

      expect(() => bookAt(at(9)), throwsA(isA<SlotTakenException>()));
      expect(store.upcoming.length, 1);
    });

    test('free the time when cancelled', () {
      bookAt(at(9));
      store.cancel(store.upcoming.single.id);

      expect(store.upcoming, isEmpty);
      expect(store.history.single.cancelled, isTrue);
      bookAt(at(9));
      expect(store.upcoming.length, 1);
    });

    test('can be rescheduled', () {
      bookAt(at(9));
      final id = store.upcoming.single.id;

      store.reschedule(id, start: at(14), professional: bia);

      expect(store.upcoming.single.start, at(14));
      expect(store.upcoming.single.professional.id, 'bia');
    });

    test('cannot be rescheduled onto another booking', () {
      bookAt(at(9));
      bookAt(at(10));
      final first = store.upcoming.first.id;

      expect(
        () => store.reschedule(first, start: at(10), professional: alex),
        throwsA(isA<SlotTakenException>()),
      );
    });

    test('move to history after they end', () {
      bookAt(at(9));
      now = at(9, 31);

      expect(store.upcoming, isEmpty);
      expect(store.history.length, 1);
    });
  });
}
