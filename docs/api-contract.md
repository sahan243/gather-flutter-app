# REST API contract

Base path: `/api`. The Flutter app accepts an override at build time with `API_BASE_URL`; the Android emulator default is `http://10.0.2.2:3000/api`.

## Endpoints

| Method | Path | Success | Behavior |
|---|---|---|---|
| GET | `/health` | 200 | Returns `{ "status": "ok" }` |
| GET | `/events` | 200 | Returns the sample event catalogue in `data` |
| GET | `/plans` | 200 | Returns all saved plans in `data` |
| POST | `/plans` | 201 for new ID, 200 for existing ID | Creates or idempotently upserts a client-ID plan |
| PUT | `/plans/:id` | 200 | Replaces the named plan's editable fields |
| DELETE | `/plans/:id` | 200 | Deletes the named plan |

## Plan payload

```json
{
  "id": "client-generated-id",
  "title": "Weekend market visit",
  "venue": "Riverside Market",
  "startsAt": "2026-12-13T10:00:00.000Z",
  "eventId": "event-2"
}
```

`eventId` is optional and is `null` for plans created without a catalogue event. The server appends an `updatedAt` timestamp to saved records. Dates are sent in ISO 8601 UTC form; the Flutter app converts them to local time for display.

## Error responses

Errors use a JSON object with an `error` message:

```json
{
  "error": "Plan name must contain 1 to 80 characters."
}
```

- **400**: malformed JSON.
- **404**: unknown route or missing plan on update/delete.
- **413**: request body exceeds the 64 KiB limit.
- **422**: missing/invalid plan fields or missing client ID.
- **500**: unexpected server error.

## Offline behavior

The app saves plan records in SQLite before making any network request. A SQLite `sync_queue` row records the plan ID, HTTP method, and JSON body for each pending change. The repository sends queued changes in order and removes each queue row only after an accepted response. If a request times out, returns an error, or has an invalid response, the plan remains available locally and the queued operation remains for a later retry. A repeated POST with the same ID is safe because the server upserts by that ID.

The local Node service stores plan data in `backend/data/plans.json` for the coursework prototype. It has no authentication and is intended for local development; a public release needs a hosted HTTPS service with an appropriate persistence setup.
