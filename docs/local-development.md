# Local development and packaging

## Android emulator

1. Start the backend from the project root: `cd backend && npm start`.
2. From another terminal, run the Flutter app: `cd mobile_app && flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`.

The Android emulator uses `10.0.2.2` to reach services on the host computer. The debug manifest permits cleartext HTTP for this local development setup only. Saved plans remain in SQLite when the backend is unavailable and are queued for retry.

## Run from Android Studio

1. Install the **Flutter** plugin from Android Studio's Plugins marketplace if it is not already installed. It also installs the Dart plugin.
2. Open the `mobile_app` folder (the folder containing `pubspec.yaml`) as the project. Do not open only its `android` subfolder.
3. If Android Studio asks for the Flutter SDK location on this computer, use `/private/tmp/flutter`. On another computer, install Flutter and select that installation's SDK folder in Android Studio's Flutter settings.
4. Start an Android virtual device from **Tools → Device Manager**. The current setup has a `Medium Phone API 37.0` emulator.
5. In Android Studio's Terminal tool window, open one terminal tab and run `cd ../backend`, then `npm start`. Leave it running.
6. Open a second terminal tab and run `cd '/Users/hirukaliyanage/Documents/ChatGPT/Sahan Project/mobile_app'`, then `/private/tmp/flutter/bin/flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`. This builds, installs, and starts Gather on the emulator. If your emulator has a different device ID, check it with `/private/tmp/flutter/bin/flutter devices` and replace `emulator-5554`.

The Flutter run process keeps the debug session attached to the terminal. Press `q` there to stop the app session; stop the API with Control+C in its terminal. The IDE Run button is also available after the Flutter plugin and SDK are configured and an Android device is selected.

## Other devices and release builds

- For an iOS simulator or physical Android phone, set `API_BASE_URL` to a reachable host address. A physical phone and development computer must be able to reach each other on the network.
- A distributable APK needs a hosted HTTPS API endpoint and a release signing key. The project currently has a local Node API and the Flutter template's debug signing configuration; neither is suitable as a public deployment setup.
- The API now accepts `DATA_DIR` for a host-mounted persistent data directory and `PORT` for the assigned service port. Its current API has no authentication or per-user data separation, so public hosting requires a suitable access-control approach before it can store real personal plans.
- Build the final APK after the hosted endpoint is available: `flutter build apk --release --dart-define=API_BASE_URL=https://<hosted-api>/api`.

## Current build state

Android and iOS platform files have been generated. A local Android **debug** APK compiled successfully at `mobile_app/build/app/outputs/flutter-apk/app-debug.apk`. A release APK has not been produced.
