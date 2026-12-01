# Flutter Booking App

A free appointment booking template in Flutter for barbershops, salons, clinics and studios. Pick a service, a professional, a day and a time, confirm, then reschedule or cancel. Light and dark themes, zero third-party packages.

*Template gratuito de agendamento para barbearias, salões e clínicas.*

## Screens

| Screen | What it includes |
|---|---|
| **Services** | Search, category filter, duration and price |
| **Choose a time** | Professional, next 14 days, only the times that are really free |
| **Confirm** | Summary, name and phone with validation |
| **Success** | Confirmation and shortcut to your bookings |
| **My bookings** | Upcoming and history, reschedule, cancel with confirmation |

## Booking rules

- Opening hours, lunch break, slot step and closed weekdays are configurable (`OpeningHours`)
- A service never crosses the break or closing time
- No double booking for the same professional
- Past times are hidden
- A cancelled booking frees its time

## Getting started

1. Clone this repository
2. Generate the platform folders (this repo ships the Dart code only):

   ```bash
   flutter create --platforms=android,ios,web .
   ```

   If it replaces any project file, restore it with `git checkout -- lib test pubspec.yaml README.md`.
3. Run:

   ```bash
   flutter pub get
   flutter test
   flutter run
   ```

## Make it yours

| What | Where |
|---|---|
| Services and team | `lib/data/catalog.dart` |
| Opening hours | `lib/logic/availability.dart` |
| Brand color | `lib/theme/app_theme.dart` |
| Currency and date format | `lib/utils/format.dart` |

## Connect your backend

Bookings live in memory (`lib/state/booking_store.dart`) and disappear when the app closes. To persist them, replace the list with your API or database calls. **Check for conflicts on the server too:** two phones can pick the same time, and only the server can decide who gets it.

## License

MIT. Free for personal and commercial projects.

Made by [Leni Junior](https://github.com/lenivalestevao). See also my [Flutter Login UI Kit](https://github.com/lenivalestevao/flutter-login-ui-kit).
