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

The UI reads state from Riverpod. In the next implementation stage, the plans controller will use a repository; the repository will write first to SQLite and queue mutations for the REST API. This gives the interface a local data source while offline and a retry point when the server becomes reachable.

```text
Screens → Riverpod controller → Plan repository → SQLite cache / sync queue
                                            ↘ REST API → server plan store
```

For the current UI stage, plans are held in memory only. The SQLite and API flow is planned but not yet connected to the screens.
