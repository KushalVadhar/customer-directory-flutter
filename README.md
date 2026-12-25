# Customer Directory

A Flutter directory for browsing DummyJSON customers. Scroll for the next 20 records, pull down to refresh, or search by name. Tap a row to open a profile with selectable contact and employment details.

[Download the Android demo](https://github.com/KushalVadhar/customer-directory-flutter/releases/latest/download/CustomerDirectory.apk)

## Pixel 9a emulator

| Directory | Profile | Search in dark mode |
| :---: | :---: | :---: |
| ![First 20 of 208 customers](screenshots/directory.png) | ![Contact and employment details for Emily Johnson](screenshots/profile.png) | ![Three matches for John](screenshots/search.png) |

Captured on Android with live DummyJSON data. Tap a copy icon to copy a single profile field or select text to copy part of an address.

## Run locally

Use Flutter 3.44.0 (Dart 3.12) and an Android SDK with a connected phone or emulator. Run `flutter doctor` to check the toolchain. No API key is needed.

```sh
git clone https://github.com/KushalVadhar/customer-directory-flutter.git
cd customer-directory-flutter
flutter pub get
flutter run
```

## Verify and build

```sh
flutter analyze
flutter test
flutter build apk --release
```

The APK is in `build/app/outputs/flutter-apk/app-release.apk`. This is a review build using Flutter's default Android debug signing configuration. Publishing to a store requires a dedicated signing key. The iOS runner is included but unverified.

## How the app works

- **Service** — `CustomerService` injects an HTTP client and preferences store. It requests only the fields needed by the two screens from [DummyJSON](https://dummyjson.com/users), with a 12-second timeout. The model flattens nested company and address data.
- **State** — Provider keeps pagination and search in one testable object shared by the directory widgets. It owns the `Directory` ChangeNotifier. Search waits 350 ms after typing stops. Each new query or refresh invalidates older requests so late responses cannot replace current results. Pagination advances by the number of rows received and merges by ID. A failed page keeps the current list and retries the same offset.
- **UI** — The directory uses a pinned search field and lazy rows, switching to two columns at 740 logical pixels. A button provides an alternative to automatic pagination. The detail route receives the selected immutable customer directly, avoiding another network request. Colors follow the system theme.
- **Tests** — Mock HTTP responses, in-memory storage and a fake source isolate network and platform dependencies. Tests cover request encoding, model mapping, cache isolation, pagination retry, stale responses, debounce, empty results, navigation and error recovery.

## Assumptions and limitations

Search uses `/users/search?q=...` and respects the server's matching rules, which may include fields beyond names. Client-side filtering could hide results and distort server pagination. The address is the customer's home address.

After a successful unfiltered load, the app saves the first page locally. A network failure can display this snapshot with a warning and retry action. Search and later pages require connectivity. Photos fall back to initials. The snapshot has no expiry and uses ordinary app preferences for synthetic data only.

## Improvements for a real deployment

For real customer data, define retention rules, protect local records and clear them on sign-out. Add server-side name-only search, cancellable requests, and device integration tests covering connectivity changes, large text and rotation.
