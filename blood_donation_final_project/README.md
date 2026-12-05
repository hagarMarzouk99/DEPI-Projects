# LifeDrop

LifeDrop is an English-language Flutter blood-donation app with working offline workflows. It uses sample donors, alerts and venues. Local records are not published or delivered to anyone.

## Working features

- Shared state keeps the home screen, requests, profile and unread badge consistent.
- Donor filters combine exact blood type, area and distance in kilometers. Counts, empty states and map markers follow the filtered results; filters can be reset.
- The embedded Flutter Map displays OpenStreetMap tiles with sample donor coordinates. Drag and pinch to explore; filtered markers and cards open donor details and a local message editor. Internet is required for tiles; failed loads show a retry action while donor cards remain usable. No API key, Google account or GPS permission is required. Attribution below the map opens OpenStreetMap copyright information. External Maps can also open the sample location.
- Request drafts validate the hospital, blood type and quantity. Requests appear immediately and can be marked completed or cancelled. Tab counters derive from actual records.
- Profile name, area, blood type and availability can be edited. The home greeting and location update with the profile.
- Notifications support reading one or all alerts. The home badge follows unread status; its visibility can be configured in settings.
- Message drafts can be created, edited, deleted and restored with Undo. Messages are never represented as sent.
- Profile, availability, requests, read status, settings and message drafts persist across restarts using device preferences. Writes are serialized, failures are visible with Retry, and invalid saved data is not overwritten during startup.
- Layouts support compact phones, large text and the system navigation inset.

## Service connections still required

Authentication, a production database, verified donor availability, real location permission/GPS, incoming messages, message delivery, push notifications and request dispatch require a backend and service configuration. These services are not implemented by the offline app. Donation venues and donor coordinates are illustrative. The blood-type selector filters exact types and does not calculate medical compatibility or eligibility.

Device preferences are for the demonstration's local state, not a production medical-record database. Uninstalling the app removes local data.

## Run and verify

From this directory:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Flutter must be on PATH. When adding native plugins on Windows, Flutter may require Windows Developer Mode for desktop plugin symlinks, even when the selected device is Android. Enable Developer Mode in Windows Settings, then rerun `flutter pub get`. Visual Studio is required only for building the Windows desktop target.

For Android-only dependency setup without changing Windows settings, run `./tool/android-dependencies.ps1`. It reads the Flutter SDK from `android/local.properties`, skips desktop plugin generation for that process, generates the Android plugin registrant, and restores the environment afterwards. Then use `flutter run --no-pub` or `flutter build apk --debug --target-platform android-x64 --no-pub` for the x64 emulator. A plain `dart pub get` does not generate the native Flutter plugin registrant and is not a substitute for this step.

The Apple implementations of shared preferences and path provider are constrained below 2.6 because their newer native-asset hook fails in this environment when Flutter's Windows SDK path contains spaces. Android uses its normal platform implementations. Revisit these constraints after validating a Flutter/toolchain update or moving the SDK to a path without spaces.

Kotlin incremental compilation is disabled in `android/gradle.properties` because the project's J: drive and the dependency cache's C: drive trigger a cross-root incremental-cache error on this Windows setup. This affects Android build caching, not app runtime behavior.

Tests cover filters, geographic marker coordinates, map dragging, tile failure and retry, request validation and status changes, persistence after reload, ordered writes, failed-save recovery, invalid stored data, message editing, profile changes, badge settings, navigation and compact layouts with doubled text size. Map-specific tests use in-memory tiles without calling the tile server. Unit storage tests use an injectable storage implementation; device plugin persistence also needs a device smoke test.

For an Android debug build after dependencies are resolved:

```sh
flutter build apk --debug --no-pub
```

After native plugins change, stop the running app and run it again. Hot reload does not install native plugin changes.

## Performance checks

Use a physical Android device for representative measurements:

```sh
flutter devices
flutter run --profile -d DEVICE_ID
```

In Flutter DevTools, record startup, scrolling, tab changes, filtering, creating a request and editing a message. Inspect UI/raster frame times and memory before and after repeated navigation. At 60 Hz the frame budget is about 16.7 ms; compare against the device's actual refresh rate. Emulator/debug measurements are useful for smoke testing, not release performance conclusions. Automated functional tests do not establish startup time, frame rate, battery usage or absence of memory leaks.

## Project files

- `lib/data/app_store.dart`: models, filters, shared state and device persistence.
- `lib/screens/`: home, donors, requests, notifications, profile, settings and drafts.
- `lib/widgets/`: reusable UI, external map action and message editor.
- `test/`: state, persistence, layout and end-to-end widget workflows.

Keep local SDK paths, signing keys, credentials and `.env` files out of version control. Commit `pubspec.lock` for repeatable dependency resolution. Android release signing still needs a production signing configuration before distribution.
