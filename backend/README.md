# Gather API

Small Node.js REST service for event browsing and personal-plan CRUD. It uses only Node's built-in modules; plan records are stored in a JSON file under `data/` for this coursework prototype.

## Run locally

Requires Node.js 20 or newer.

```sh
npm start
```

The service listens on port `3000` by default. Set `PORT` to use another port.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/health` | Check service status |
| GET | `/api/events` | Return the sample event catalogue |
| GET | `/api/plans` | Read saved plans |
| POST | `/api/plans` | Create or idempotently upsert a client-ID plan |
| PUT | `/api/plans/:id` | Update a saved plan |
| DELETE | `/api/plans/:id` | Delete a saved plan |

Plan fields are `id`, `title`, `venue`, `startsAt`, and optional `eventId`. Requests with missing or invalid title, venue, or date are rejected with HTTP 422. This prototype has no authentication and is intended for development until deployed behind an appropriate service configuration.
