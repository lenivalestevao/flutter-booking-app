import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/booking_store.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'schedule_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = BookingScope.of(context);
    final upcoming = store.upcoming;
    final history = store.history;

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: upcoming.isEmpty && history.isEmpty
          ? const _Empty()
          : Centered(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (upcoming.isNotEmpty) const SectionTitle('Upcoming'),
                  for (final booking in upcoming)
                    _BookingCard(booking: booking, active: true),
                  if (history.isNotEmpty) const SectionTitle('History'),
                  for (final booking in history)
                    _BookingCard(booking: booking, active: false),
                ],
              ),
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_busy_outlined, size: 64),
          SizedBox(height: 12),
          Text('No bookings yet'),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.active});

  final Booking booking;
  final bool active;

  Future<void> _cancel(BuildContext context) async {
    final store = BookingScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: Text(
          '${booking.service.name} on ${Format.date(booking.start)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    store.cancel(booking.id);
    if (context.mounted) showMessage(context, 'Booking cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final status = booking.cancelled ? 'Cancelled' : 'Done';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          children: [
            ListTile(
              leading: Icon(booking.service.icon),
              title: Text(
                booking.service.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${Format.date(booking.start)} at '
                '${Format.time(booking.start)}\n${booking.professional.name}',
              ),
              isThreeLine: true,
              trailing: active ? null : Text(status),
            ),
            if (active)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _cancel(context),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ScheduleScreen(
                          service: booking.service,
                          booking: booking,
                        ),
                      ),
                    ),
                    child: const Text('Reschedule'),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
