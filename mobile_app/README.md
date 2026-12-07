# Gather app

Initial Flutter UI stage for the local events and personal plans coursework app.

## Current stage

- Dashboard, Discover, Event details, My plans, and Add/Edit plan screens are scaffolded.
- Riverpod holds plan state for this UI stage.
- Event examples are static placeholders.
- REST API and SQLite offline synchronisation are the next implementation stages.

The current workspace does not have the Flutter SDK. Once installed, create the Android and iOS platform folders from this directory with `flutter create --platforms=android,ios .`, then fetch packages and run the app. Dependencies are pinned to compatible major versions: Riverpod for state management, `http` for REST calls, and SQLite via `sqflite` for offline persistence.
