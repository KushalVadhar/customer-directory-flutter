# Customer Directory

Browse DummyJSON customers, search by name and keep selected profiles available offline. Built with Flutter, Provider and HTTP.

[Download the Android demo](https://github.com/KushalVadhar/customer-directory-flutter/releases/latest/download/CustomerDirectory.apk)

## Pixel 9a emulator

| Directory | Profile | Search in dark mode | Offline favorites |
| :---: | :---: | :---: | :---: |
| ![First 20 of 208 customers](screenshots/directory.png) | ![Contact and employment details for Emily Johnson](screenshots/profile.png) | ![Three matches for John](screenshots/search.png) | ![Favorites after an offline restart](screenshots/favorites.png) |

The Pixel 9a emulator loaded live DummyJSON records. The last screenshot shows saved profiles after a restart without network access. [View the cached directory and Retry button](screenshots/offline.png).

## Try it in a minute

1. Scroll past the first 20 customers. Pull down at the top to refresh.
2. Search for `John` and open Emily Johnson. Tap the star to save her profile. Call and Email open the device’s dialer and mail composer. Nothing is sent automatically.
3. Clear the search and tap **Favorites**. Search for `Dooley` to find Emily by company. This lookup works offline, even after a restart.
4. Tap the contrast icon on the directory to choose **Light**, **Dark** or **System**. The app remembers the choice.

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

- **Service** — `CustomerService` injects an HTTP client and preferences store. It requests only the fields used by the directory and profiles from [DummyJSON](https://dummyjson.com/users), with a 12-second timeout. The model flattens nested company and address data.
- **State** — Provider keeps pagination and search in one testable object shared by the directory widgets. It owns the `Directory` ChangeNotifier. Search waits 350 ms after typing stops. Each new query or refresh invalidates older requests so late responses cannot replace current results. Pagination advances by the number of rows received and merges by ID. A failed page keeps the current list and retries the same offset.
- **UI** — The directory uses a pinned search field and lazy rows, switching to two columns at 740 logical pixels. A button provides an alternative to automatic pagination. The detail route receives the selected immutable customer directly, avoiding another network request. Colors follow the system theme by default.
- **Local preferences** — A separate `Preferences` notifier owns the theme and starred profiles. Each star observes only its own customer ID. Serializing writes keeps rapid taps in order. Local search sorts favorites alphabetically and never calls the API.
- **Tests** — Mock HTTP responses, in-memory storage and a fake source isolate network and platform dependencies. Tests cover request encoding, model mapping, cache isolation, pagination retry, stale responses, debounce, empty results, navigation, error recovery, offline favorites, avatar recovery after reconnecting, rapid changes and theme switching.

## Assumptions and limitations

Search uses `/users/search?q=...` and respects the server's matching rules, which may include fields beyond names. Client-side filtering could hide results and distort server pagination. The address is the customer's home address.

After a successful unfiltered load, the app saves the first page locally. A network failure can display this snapshot with a warning and retry action. Directory search and later pages require connectivity. Favorites store a separate copy of each profile at the time you star it. To update a saved profile, unstar it and star the latest directory entry. Photos require connectivity on a cold start and fall back to initials. Both caches use ordinary app preferences for synthetic data only and have no expiry.

Calling and composing mail require compatible apps. If neither is installed, the profile still offers copy buttons for all fields. The sample contact details are synthetic.

## Improvements for a real deployment

For real customer data, define retention rules, protect local records and clear them on sign-out. Add server-side name-only search, cancellable requests, and device integration tests covering connectivity changes, large text and rotation.
