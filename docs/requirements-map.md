# Coursework requirements map

This file translates the attached CI6330 Coursework 2 brief into a working checklist. It does not replace the official brief or any later instructions from the module team.

| Brief requirement | Current project plan | Evidence to prepare |
|---|---|---|
| Entertainment and Lifestyle area | Local events and personal plans app | Explain the relationship to the assigned area |
| Five functional screens minimum | Dashboard, Discover, Event details, My plans, Add/Edit plan | Wireframes and final screenshots |
| Backend integration | REST API draft in `backend/`; client connection remains to be implemented | Endpoint descriptions and selected code snippets |
| CRUD operations | Add/edit/delete UI is scaffolded; server supports plan CRUD; client integration remains | Functional test cases and API evidence |
| Offline feature | SQLite and sync queue planned; not implemented yet | Offline/online flow diagram and sync evidence |
| State management | Riverpod is used for initial in-memory plan state | Explain providers and data flow |
| Architecture separation | UI, state/business logic, repository, local database, API client | Architecture diagram and folder explanations |
| Custom component | To be selected during UI implementation | Screenshot and brief explanation of its purpose |
| Validation and error handling | Validate plan fields and handle API/network failures | Test cases for invalid input and failures |
| Technical PDF report | Prepare after implementation and testing | Required sections, figures, references and appendices |
| Version control | Use progressive, meaningful Git commits | Repository history |
| Release APK and presentation | Produce and link in report appendices | Google Drive links with required sharing access |

## Decisions still to make during implementation

- Backend framework and hosting.
- Event data source (seeded sample data or a suitable external source).
- Offline conflict policy for edits made on more than one device.
- Visual design and the app's distinctive feature, based on the student's own contribution.
