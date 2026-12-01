import 'package:flutter/material.dart';

import '../logic/availability.dart';
import '../models/models.dart';

/// Thrown when the chosen time is no longer free.
class SlotTakenException implements Exception {
  const SlotTakenException();

  @override
  String toString() => 'This time is no longer available.';
}

/// Keeps bookings in memory. Swap the list for your database or API calls.
class BookingStore extends ChangeNotifier {
  BookingStore({
    DateTime Function()? clock,
    this.hours = const OpeningHours(),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final OpeningHours hours;
  final List<Booking> _bookings = [];
  int _nextId = 1;

  DateTime get now => _clock();

  /// Active bookings that have not finished, soonest first.
  List<Booking> get upcoming {
    final current = now;
    return _bookings
        .where((b) => !b.cancelled && b.end.isAfter(current))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  /// Finished and cancelled bookings, newest first.
  List<Booking> get history {
    final current = now;
    return _bookings
        .where((b) => b.cancelled || !b.end.isAfter(current))
        .toList()
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  List<DateTime> slotsFor({
    required DateTime day,
    required Service service,
    required Professional professional,
    String? ignoreBookingId,
  }) {
    if (!professional.offers(service)) return const [];
    return availableSlots(
      day: day,
      duration: service.duration,
      professionalId: professional.id,
      bookings: _bookings,
      now: now,
      hours: hours,
      ignoreBookingId: ignoreBookingId,
    );
  }

  Booking book({
    required Service service,
    required Professional professional,
    required DateTime start,
    required String customerName,
    required String phone,
  }) {
    final free = slotsFor(
      day: start,
      service: service,
      professional: professional,
    );
    if (!free.contains(start)) throw const SlotTakenException();

    final booking = Booking(
      id: 'B${_nextId++}',
      service: service,
      professional: professional,
      start: start,
      customerName: customerName.trim(),
      phone: phone.trim(),
    );
    _bookings.add(booking);
    notifyListeners();
    return booking;
  }

  Booking reschedule(
    String id, {
    required DateTime start,
    required Professional professional,
  }) {
    final index = _indexOfActive(id);
    final old = _bookings[index];
    final free = slotsFor(
      day: start,
      service: old.service,
      professional: professional,
      ignoreBookingId: id,
    );
    if (!free.contains(start)) throw const SlotTakenException();

    final updated = old.copyWith(start: start, professional: professional);
    _bookings[index] = updated;
    notifyListeners();
    return updated;
  }

  void cancel(String id) {
    final index = _indexOfActive(id);
    _bookings[index] = _bookings[index].copyWith(cancelled: true);
    notifyListeners();
  }

  int _indexOfActive(String id) {
    final index = _bookings.indexWhere((b) => b.id == id && !b.cancelled);
    if (index < 0) throw StateError('No active booking with id $id');
    return index;
  }
}

/// Gives every screen access to the [BookingStore] and rebuilds on changes.
class BookingScope extends InheritedNotifier<BookingStore> {
  const BookingScope({
    super.key,
    required BookingStore store,
    required super.child,
  }) : super(notifier: store);

  static BookingStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<BookingScope>();
    assert(scope != null, 'BookingScope not found above this widget');
    return scope!.notifier!;
  }
}
