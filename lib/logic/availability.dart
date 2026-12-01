import '../models/models.dart';

/// Business hours, in minutes after midnight.
class OpeningHours {
  const OpeningHours({
    this.openMinute = 9 * 60,
    this.closeMinute = 18 * 60,
    this.breakStartMinute = 12 * 60,
    this.breakEndMinute = 13 * 60,
    this.stepMinutes = 30,
    this.closedWeekdays = const {DateTime.sunday},
  });

  final int openMinute;
  final int closeMinute;
  final int breakStartMinute;
  final int breakEndMinute;
  final int stepMinutes;
  final Set<int> closedWeekdays;

  bool isOpenOn(DateTime day) => !closedWeekdays.contains(day.weekday);
}

/// Start times on [day] when a professional can take a job of [duration].
///
/// A slot is offered only if it is in the future, ends before closing,
/// stays out of the break and does not overlap an active booking of the same
/// professional. Use [ignoreBookingId] while rescheduling, so a booking does
/// not block itself.
List<DateTime> availableSlots({
  required DateTime day,
  required Duration duration,
  required String professionalId,
  required Iterable<Booking> bookings,
  required DateTime now,
  OpeningHours hours = const OpeningHours(),
  String? ignoreBookingId,
}) {
  if (!hours.isOpenOn(day)) return const [];

  final busy = bookings
      .where((b) =>
          !b.cancelled &&
          b.id != ignoreBookingId &&
          b.professional.id == professionalId)
      .toList();
  final slots = <DateTime>[];

  for (var minute = hours.openMinute;
      minute + duration.inMinutes <= hours.closeMinute;
      minute += hours.stepMinutes) {
    final endMinute = minute + duration.inMinutes;
    final inBreak = minute < hours.breakEndMinute &&
        endMinute > hours.breakStartMinute;
    if (inBreak) continue;

    final start = DateTime(day.year, day.month, day.day, 0, minute);
    if (!start.isAfter(now)) continue;

    final end = start.add(duration);
    final overlaps =
        busy.any((b) => start.isBefore(b.end) && end.isAfter(b.start));
    if (!overlaps) slots.add(start);
  }
  return slots;
}
