# Gather app

Initial Flutter UI stage for the local events and personal plans coursework app.

## Current stage

- Dashboard, Discover, Event details, My plans, and Add/Edit plan screens are scaffolded.
- Riverpod AsyncNotifier exposes plan state from the repository.
- Personal plans use SQLite as a local-first store and queue POST, PUT, and DELETE mutations for REST synchronisation.
- The app retries synchronisation on startup, after a local change, when it resumes, and from the My plans sync action.
- Discover reads the event catalogue from the backend and falls back to bundled sample events offline.

The Android and iOS platform folders have been generated. Flutter 3.50.0 was installed under `/private/tmp` for this build session and is not on the system PATH. On another machine, install Flutter, then run `flutter pub get`. Dependencies are pinned to compatible major versions: Riverpod for state management, `http` for REST calls, and SQLite via `sqflite` for offline persistence.

## API address

The Android emulator default is `http://10.0.2.2:3000/api`. Override it with `--dart-define=API_BASE_URL=...` when running the app. Use the host's loopback address for an iOS simulator, the computer's LAN address for a physical device on the same network, and an HTTPS host for a release build.
