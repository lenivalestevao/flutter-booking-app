import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/booking_store.dart';
import 'theme/app_theme.dart';

void main() => runApp(BookingApp(store: BookingStore()));

class BookingApp extends StatelessWidget {
  const BookingApp({super.key, required this.store});

  final BookingStore store;

  @override
  Widget build(BuildContext context) {
    return BookingScope(
      store: store,
      child: MaterialApp(
        title: 'Booking App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
