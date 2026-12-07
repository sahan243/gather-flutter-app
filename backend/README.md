# Gather API

Small Node.js REST service for event browsing and personal-plan CRUD. It uses only Node's built-in modules; plan records are stored in a JSON file under `data/` for this coursework prototype.

## Run locally

Requires Node.js 20 or newer.

```sh
npm start
```

The service listens on port `3000` by default. Set `PORT` to use another port.
By default, plan data is stored in `backend/data/plans.json`. Set `DATA_DIR` to use a mounted persistent directory, for example `DATA_DIR=/var/data`.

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

## Hosting preparation

The API can use a host-provided persistent volume by setting `DATA_DIR` to the volume mount path. Set `PORT` to the port supplied by the hosting service. Use a host that provides HTTPS in front of the service and persistent storage for plan data. The API currently has no authentication or per-user data separation, so it is not suitable for storing private plans on a public service as-is.

## Deploy with Render

The repository root contains a `render.yaml` Blueprint for the API. In Render, create a new Blueprint and connect the GitHub repository `sahan243/gather-flutter-app`. Render will detect this file and configure the Node service, `/api/health` check, and a 1 GB persistent disk mounted at `/var/data`.

The persistent disk requires a paid Render web service. Confirm the current plan and price in Render before creating the service. The API has no login or per-user plan ownership, so treat this as a public coursework demo only; do not store personal or confidential plans. The public URL will use HTTPS and can be used as `https://<service-name>.onrender.com/api` for the Flutter `API_BASE_URL`.
