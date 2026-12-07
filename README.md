# Local Events and Plans

An individual Flutter coursework project for **CI6330 Mobile Application Development**. The agreed starting concept is an app for browsing local events and keeping a personal plan of events to attend.

## Coursework targets

- Flutter and Dart application with at least five functional screens, excluding authentication.
- Backend integration through a REST API with create, read, update, and delete operations.
- Offline access to saved plans, with local changes queued for synchronisation when connectivity returns.
- A clear architecture, state management, input validation, and error handling.
- Technical report, test evidence, public source repository, release APK, and a presentation as required by the brief.

## Initial screen map

1. **Dashboard** — entry point and summary of upcoming saved plans.
2. **Discover** — browse and search available events.
3. **Event details** — inspect an event and save it to a personal plan.
4. **My plans** — view, edit, and remove saved plans.
5. **Add or edit plan** — create and update a plan with validated fields.

This is a starting scope. The feature choices and final project idea should be reviewed against the student's own interests and the coursework's originality criterion before the report is written.

## Proposed technical structure

- Flutter / Dart client.
- Riverpod for app state.
- SQLite local store for saved plans and pending changes.
- REST backend for persistent server data and CRUD operations.
- Repository layer to choose local or remote data paths and synchronise pending changes.

The app screen scaffold, REST API, SQLite local-first plan storage, sync queue, and visible sync status are in `mobile_app/` and `backend/`. Discover reads events from the API and uses bundled sample events as an offline fallback. Android/iOS platform files are generated, and a debug APK has compiled. A release APK still needs a hosted HTTPS API and release signing configuration.

## Coursework details

- Allocated area: **Entertainment and Lifestyle** (student ID digit sum 34; 34 modulo 5 is 4).
- Submission deadline stated in the draft brief: **15 December 2026, 3:55 pm**.
- The brief says use of generative AI must be declared in an acknowledgement section. Keep a truthful record of any AI assistance used.

## Repository

Public source repository: [sahan243/gather-flutter-app](https://github.com/sahan243/gather-flutter-app). The `main` branch contains the progressive coursework development history.
