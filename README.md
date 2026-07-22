# Event Hall Booking App

[![Flutter](https://img.shields.io/badge/Flutter-3.7%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.7%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![SQLite](https://img.shields.io/badge/SQLite-sqflite-003B57?logo=sqlite&logoColor=white)](https://pub.dev/packages/sqflite)
[![Android](https://img.shields.io/badge/Android-supported-3DDC84?logo=android&logoColor=white)](https://developer.android.com/)


A cross-platform Flutter application for booking event halls. Users can register, browse halls, place and manage bookings, view booking history, and generate receipts, while administrators get a dedicated dashboard to manage users and bookings — all backed by a local SQLite database.

## Features

- **Authentication** — user registration and login with hashed passwords (`crypto`)
- **Hall browsing** — view available event halls (Garden, Grand, Oceanview) with imagery
- **Booking management** — create, edit, and review hall bookings with date/time and add-on items
- **Booking history & receipts** — look back at past bookings and generate a receipt view
- **Admin dashboard** — separate admin login to manage the user list and all bookings
- **Profile management** — edit personal details after registration
- **Local persistence** — data stored on-device via SQLite (`sqflite`) and session state via `shared_preferences`

## Tech Stack

| Layer            | Technology                                      |
|------------------|--------------------------------------------------|
| Framework        | Flutter / Dart                                   |
| Local database   | SQLite via [`sqflite`](https://pub.dev/packages/sqflite) |
| Session storage  | [`shared_preferences`](https://pub.dev/packages/shared_preferences) |
| Password hashing | [`crypto`](https://pub.dev/packages/crypto)      |
| Image loading    | [`cached_network_image`](https://pub.dev/packages/cached_network_image) |
| Date/time format | [`intl`](https://pub.dev/packages/intl)          |

## Project Structure

```
lib/
├── main.dart                      # App entry point & route configuration
├── welcome_page.dart               # Landing screen
├── login_page.dart                 # User login
├── register_page.dart              # User registration
├── session.dart                    # Session/auth helpers
├── database_helper.dart            # SQLite schema & database access
├── home_screen.dart                # Hall selection home screen
├── home_screen_details.dart        # Hall detail view
├── profile.dart                    # User profile view
├── edit_profile_screen.dart        # Edit user profile
├── booking_form_page.dart          # Create a new booking
├── edit_booking_page.dart          # Edit an existing booking
├── edit_booking_screen.dart        # Booking edit screen
├── booking_history_page.dart       # Past bookings list
├── booking_management_screen.dart  # Booking management (admin)
├── receipt_page.dart               # Booking receipt view
├── admin_main_dashboard.dart        # Admin dashboard
└── user_list_screen.dart           # Admin: manage registered users
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.7 or later)
- A configured target platform toolchain (Android Studio / Xcode / Visual Studio, depending on target)
- A connected device or emulator

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd "mobile ubiquitous project"

# Install dependencies
flutter pub get

# Run the app
flutter run
```

To build for a specific platform:

```bash
flutter build apk        # Android
flutter build ios        # iOS
flutter build windows     # Windows
flutter build macos       # macOS
flutter build linux       # Linux
flutter build web         # Web
```

### Default Admin Login

On first launch, the app seeds a default administrator account for demo purposes:

```
Username: admin
Password: admin123
```

> Change or remove this default account before using the app beyond local development/testing.

## Running Tests

```bash
flutter test
```

## License

No license has been specified for this project yet.
