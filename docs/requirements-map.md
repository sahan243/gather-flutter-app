# Coursework requirements map

This file translates the attached CI6330 Coursework 2 brief into a working checklist. It does not replace the official brief or any later instructions from the module team.

| Brief requirement | Current project plan | Evidence to prepare |
|---|---|---|
| Entertainment and Lifestyle area | Local events and personal plans app | Explain the relationship to the assigned area |
| Five functional screens minimum | Dashboard, Discover, Event details, My plans, Add/Edit plan | Wireframes and final screenshots |
| Backend integration | Local Node.js REST API and Flutter plan/events clients are implemented; `DATA_DIR` supports mounted persistent storage; public HTTPS hosting and access control remain open | Endpoint descriptions and selected code snippets |
| CRUD operations | Add/edit/delete flow uses matching client queue and server CRUD endpoints | Functional test cases and API evidence |
| Offline feature | SQLite stores plans and pending POST/PUT/DELETE operations for later retry | Offline/online flow diagram and sync evidence |
| State management | Riverpod AsyncNotifier reads the repository and exposes plan state | Explain providers and data flow |
| Architecture separation | UI, state/business logic, repository, local database, API client | Architecture diagram and folder explanations |
| Custom component | Colorful event cards, category filters, date tiles, and reusable plan cards are implemented as app widgets; the plan form warns when another saved plan has the same date | Screenshot and brief explanation of their purpose |
| Validation and error handling | Validate plan fields and handle API/network failures | Test cases for invalid input and failures |
| Technical PDF report | Not started; prepare from final implementation and the student's own analysis | Required sections, figures, references and appendices |
| Version control | Public repository created and progressive commits pushed to `main` | [Repository and history](https://github.com/sahan243/gather-flutter-app) |
| Release APK and presentation | Android debug APK compiled; release needs a hosted HTTPS API and release signing; presentation not started | Google Drive links with required sharing access |

## Current implementation decisions

- The backend is a small Node.js service using built-in modules; hosting remains open.
- Events currently come from a seeded sample catalogue, with a bundled offline fallback.
- The sync queue protects unsent local edits. Multi-device conflict resolution is not implemented.
- The distinctive feature and visual direction still need the student's own contribution and review.

## Next build steps

1. Review the app screens and choose a personal feature or design contribution that can be explained in the viva.
2. Complete the implementation and capture evidence for CRUD, validation, and offline retry behavior.
3. Choose a hosting service with durable storage, deploy the API over HTTPS, and configure a release signing key.
4. Compile the signed release APK, prepare the student's report and presentation, then place the required deliverables in Google Drive.

The current environment has no connected hosting or Google Drive setup, so those external publishing steps are not complete. The public GitHub source repository is available above.
