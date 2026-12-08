# Pakeeza Menu Maker 2.0

An offline-first Flutter Android application for preparing daily restaurant menus and sharing formatted text through WhatsApp.

## Product decisions

- Android-first Flutter application
- One restaurant profile per installation
- Fully local/offline data storage
- WhatsApp text publishing (the user confirms and sends messages)
- Pakistani Rupees (PKR), English and Urdu-ready data model

## Getting started

1. Install Flutter stable and Android Studio / Android SDK.
2. Generate the Android platform folder once: `flutter create . --platforms=android --project-name pakeeza_menu_maker`.
3. Run `flutter pub get`.
4. Generate Drift database code: `dart run build_runner build --delete-conflicting-outputs`.
5. Run `flutter run`.

## Architecture

Feature-first structure with presentation, domain and data boundaries. Drift/SQLite is the local source of truth; Riverpod manages application state. No backend, account or internet connection is required for core features.

## Current milestone

Milestone 1 establishes the Flutter app shell, navigation, theme, local database schema and Android APK CI workflow. Feature modules will be implemented incrementally.
