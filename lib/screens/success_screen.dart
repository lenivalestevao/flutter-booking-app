import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: BottomAction(
        label: 'View my bookings',
        onPressed: () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const HomeShell(initialIndex: 1),
          ),
          (_) => false,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 96,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                "You're booked",
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                '${booking.service.name} with ${booking.professional.name}\n'
                '${Format.date(booking.start)} at '
                '${Format.time(booking.start)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
