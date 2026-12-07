# Gather app

Initial Flutter UI stage for the local events and personal plans coursework app.

## Current stage

- Dashboard, Discover, Event details, My plans, and Add/Edit plan screens are scaffolded.
- Riverpod AsyncNotifier exposes plan state from the repository.
- Personal plans use SQLite as a local-first store and queue POST, PUT, and DELETE mutations for REST synchronisation.
- The app retries synchronisation on startup, after a local change, when it resumes, and from the My plans sync action.
- Event examples are static placeholders; loading the catalogue from the backend remains to be added.

The current workspace does not have the Flutter SDK. Once installed, create the Android and iOS platform folders from this directory with `flutter create --platforms=android,ios .`, then fetch packages and run the app. Dependencies are pinned to compatible major versions: Riverpod for state management, `http` for REST calls, and SQLite via `sqflite` for offline persistence.
