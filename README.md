# Pakeeza Menu Maker 2.0

Offline-first Flutter app for Pakistani restaurants, naan shops, tandoors and dhabas.

## Product rules
- One restaurant profile per installation.
- All core data stays on the device in SQLite.
- Prices use whole Pakistani Rupees (PKR).
- Build a daily menu and share the prepared text through the Android share sheet / WhatsApp.
- The user always chooses the recipient and sends the message.
- No account, backend, cloud sync, online ordering or payment processing.

## Development
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

## Android APK
GitHub Actions workflow `.github/workflows/android-build.yml` builds a release APK and uploads it as the `pakeeza-menu-maker-release` artifact.

## Current implementation
- Flutter app shell and bottom navigation.
- Drift / SQLite local database schema.
- Dish library: create, edit, search, categorize, archive and delete dishes.
- Daily menu: select dishes, preserve price snapshots, add announcements and preview/share formatted text.
- Restaurant profile: name, phone, WhatsApp number, address, menu heading and closing message.
- Menu history with saved item/message snapshots.

The app is being built incrementally. Backup/restore, templates, full Urdu localization/RTL, and legacy SharedPreferences migration remain planned work.


Source extraction is automated by the repository workflow. The Android build workflow is installed separately after extraction.
