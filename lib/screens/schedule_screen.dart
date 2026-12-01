import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/booking_store.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'confirm_screen.dart';

/// Pick a professional, a day and a time.
/// Pass [booking] to reschedule it instead of creating a new one.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.service, this.booking});

  final Service service;
  final Booking? booking;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const int _daysAhead = 14;

  late final List<Professional> _team =
      professionals.where((p) => p.offers(widget.service)).toList();
  late Professional _professional = widget.booking?.professional ?? _team.first;
  DateTime? _day;
  DateTime? _slot;

  List<DateTime> _slotsOn(BookingStore store, DateTime day) => store.slotsFor(
        day: day,
        service: widget.service,
        professional: _professional,
        ignoreBookingId: widget.booking?.id,
      );

  void _continue(BookingStore store, DateTime slot) {
    final booking = widget.booking;
    if (booking == null) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ConfirmScreen(
            service: widget.service,
            professional: _professional,
            start: slot,
          ),
        ),
      );
      return;
    }
    try {
      store.reschedule(booking.id, start: slot, professional: _professional);
      showMessage(context, 'Booking moved to ${Format.date(slot)}');
      Navigator.pop(context);
    } on SlotTakenException catch (error) {
      showMessage(context, error.toString());
      setState(() => _slot = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = BookingScope.of(context);
    final today = store.now;
    final days = List.generate(
      _daysAhead,
      (i) => DateTime(today.year, today.month, today.day + i),
    );
    // Until the user taps a day, show the first one that has a free time.
    final day = _day ??
        days.firstWhere(
          (d) => _slotsOn(store, d).isNotEmpty,
          orElse: () => days.first,
        );
    final slots = _slotsOn(store, day);
    final selected = slots.contains(_slot) ? _slot : null;
    final rescheduling = widget.booking != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(rescheduling ? 'Reschedule' : 'Choose a time'),
      ),
      bottomNavigationBar: BottomAction(
        label: rescheduling ? 'Save new time' : 'Continue',
        onPressed:
            selected == null ? null : () => _continue(store, selected),
      ),
      body: Centered(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            ServiceCard(service: widget.service),
            const SectionTitle('Professional'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final person in _team)
                  ChoiceChip(
                    avatar: CircleAvatar(child: Text(person.initials[0])),
                    label: Text(person.name),
                    selected: person.id == _professional.id,
                    onSelected: (_) => setState(() {
                      _professional = person;
                      _slot = null;
                    }),
                  ),
              ],
            ),
            const SectionTitle('Day'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final date in days)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(Format.date(date)),
                        selected: date == day,
                        onSelected: _slotsOn(store, date).isEmpty
                            ? null
                            : (_) => setState(() {
                                  _day = date;
                                  _slot = null;
                                }),
                      ),
                    ),
                ],
              ),
            ),
            const SectionTitle('Time'),
            if (slots.isEmpty)
              const Text('No free times on this day. Try another one.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final slot in slots)
                    ChoiceChip(
                      label: Text(Format.time(slot)),
                      selected: slot == selected,
                      onSelected: (_) => setState(() {
                        _day = day;
                        _slot = slot;
                      }),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
