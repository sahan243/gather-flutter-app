# Screen flow and data ownership

## Screen flow

| Screen | Main action | Data involved |
|---|---|---|
| Dashboard | Review upcoming plans and open discovery | Saved plans |
| Discover | Search the event catalogue and open an event | Event records |
| Event details | Save an event to personal plans | Event and plan records |
| My plans | View, edit, and delete saved plans | Plan records |
| Add/Edit plan | Validate and save a personal plan | Plan record |

Navigation uses a Material 3 bottom bar for Dashboard, Discover, and My plans. Event details and the plan form open as separate routes so they remain independent functional screens.

## Data flow

The UI reads state from Riverpod. Discover fetches the event catalogue from the REST API and falls back to sample events when the server is unavailable. The plans controller uses a repository; the repository writes first to SQLite and queues mutations for the REST API. The app retries at startup, after local changes, when it returns to the foreground, and from the sync action on My plans. This gives the interface a local data source while offline and a retry point when the server becomes reachable.

When adding or editing a plan, the form checks saved plans and displays a same-day reminder if another plan already uses that date. This is a heads-up only: plans currently store a date without a time or duration, so the app does not claim to detect actual time overlaps.

The My plans list is ordered by start date, with the nearest plans first.

```text
Screens → Riverpod AsyncNotifier → Plan repository → SQLite cache / sync queue
                                                 ↘ REST API → server plan store
```

Plan reads come from SQLite. New, edited, and deleted plans are written locally first, then queued as POST, PUT, or DELETE operations. The queue is retained after network or API errors and retried at app start, after local changes, on app resume, or when the user taps Sync. Remote records are merged without overwriting a local record that still has an unsynchronised change.
