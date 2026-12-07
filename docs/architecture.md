# Application architecture

## Layers and responsibilities

```text
Flutter screens
  └── Riverpod AsyncNotifier (plans state and user actions)
        └── PlanRepository (local-first reads/writes and sync orchestration)
              ├── LocalPlanStore (SQLite plan cache and durable sync queue)
              └── PlanApi (REST requests and response/error handling)
                    └── Node.js REST API → JSON-backed server plan store
```

| Layer | Main files | Responsibility |
|---|---|---|
| Presentation | `mobile_app/lib/src/features/**/**_screen.dart` | Render screens, collect input, navigate, and show sync state |
| State management | `plans_controller.dart` | Expose plans through Riverpod and handle add, edit, delete, and sync actions |
| Domain | `plan.dart`, `event.dart` | Represent plans and event catalogue records |
| Data/repository | `plan_repository.dart` | Save locally first and coordinate queued remote synchronisation |
| Local data | `local_plan_store.dart` | Persist plans and retryable mutation queue in SQLite |
| Remote data | `plan_api.dart`, `events_provider.dart` | Read and write REST resources with timeouts, status checks, and response-shape validation; Discover falls back to sample event data offline |
| Backend | `backend/src/server.js` | Serve sample events and plan CRUD endpoints; validate input and persist plans |

## Plan fields

| Field | Type | Meaning |
|---|---|---|
| `id` | string | Client-generated stable identifier, allowing offline creation before contacting the server |
| `title` | string | User-visible name for the planned event |
| `venue` | string | Place where the plan happens |
| `startsAt` / `starts_at` | ISO 8601 string | Date/time; API stores UTC and the app displays local time |
| `eventId` / `event_id` | nullable string | Reference to a catalogue event when the plan came from Discover |
| `sync_state` | string (local only) | `pending_create`, `pending_update`, `pending_delete`, or `synced` |

## Sync queue fields

| Field | Type | Meaning |
|---|---|---|
| `id` | integer | Local queue row identifier and processing order |
| `plan_id` | string | Plan affected by the queued request; unique so newer local edits replace older queued edits |
| `method` | string | `POST`, `PUT`, or `DELETE` request to send |
| `body` | JSON string | Plan payload for create/update; omitted for delete |

## Synchronisation rules

1. Read plans from SQLite so a network outage does not block the saved-plan screen.
2. Save a create or edit to SQLite and update its queue row in the same database transaction.
3. Mark a delete locally and queue it; if an unsent create is deleted, discard both the local row and its queued create.
4. Send queued operations in order. Remove a queue item only after the API accepts it. A delete response of 404 counts as already deleted.
5. Fetch the server plan list and merge it into locally synced records. Keep a local record that still has a pending change, so a refresh cannot erase unsent work.
6. Retry at startup, after local edits, when returning to the foreground, or from the Sync action. Failed requests leave the queue intact.

This conflict rule protects unsent local edits. It does not implement multi-device merge or field-level conflict resolution; that would need a version/updated-time policy if the project later supports concurrent editing across devices.

## API methods

| Method | Endpoint | Use |
|---|---|---|
| GET | `/api/events` | Read sample event catalogue |
| GET | `/api/plans` | Fetch plans after queued changes have synced |
| POST | `/api/plans` | Create a plan; repeated client IDs are upserted idempotently |
| PUT | `/api/plans/:id` | Update a plan, falling back to POST if the server no longer has that ID |
| DELETE | `/api/plans/:id` | Delete a plan; a 404 is treated as already deleted by the client |

## Package choices

- [Riverpod](https://pub.dev/packages/flutter_riverpod) provides asynchronous app state and separates UI from data access.
- [sqflite](https://pub.dev/packages/sqflite) provides a device-local SQLite database for saved plans and the retry queue.
- [http](https://pub.dev/packages/http) provides REST calls with an injectable client and timeout handling.
- [path](https://pub.dev/packages/path) builds a portable SQLite database path.
