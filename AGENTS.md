# Hanzishu

- Flutter/Dart app for learning Chinese characters, targeting Android, iOS, and web.
- Entry point: `lib/main.dart`. Screens: `lib/ui`. Learning logic: `lib/engine`. Content: `lib/data`.
- English and Chinese strings: `lib/localization`. Preserve existing localization IDs.

## Web commands

Run from the project root:

```bash
flutter run -d chrome        # Preferred local development
flutter build web --release # Release output: build/web
```
