# Local development and packaging

## Android emulator

1. Start the backend from the project root: `cd backend && npm start`.
2. From another terminal, run the Flutter app: `cd mobile_app && flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`.

The Android emulator uses `10.0.2.2` to reach services on the host computer. The debug manifest permits cleartext HTTP for this local development setup only. Saved plans remain in SQLite when the backend is unavailable and are queued for retry.

## Other devices and release builds

- For an iOS simulator or physical Android phone, set `API_BASE_URL` to a reachable host address. A physical phone and development computer must be able to reach each other on the network.
- A distributable APK needs a hosted HTTPS API endpoint and a release signing key. The project currently has a local Node API and the Flutter template's debug signing configuration; neither is suitable as a public deployment setup.
- The API now accepts `DATA_DIR` for a host-mounted persistent data directory and `PORT` for the assigned service port. Its current API has no authentication or per-user data separation, so public hosting requires a suitable access-control approach before it can store real personal plans.
- Build the final APK after the hosted endpoint is available: `flutter build apk --release --dart-define=API_BASE_URL=https://<hosted-api>/api`.

## Current build state

Android and iOS platform files have been generated. A local Android **debug** APK compiled successfully at `mobile_app/build/app/outputs/flutter-apk/app-debug.apk`. A release APK has not been produced.
