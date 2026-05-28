# Known Limitations — TOGA Flutter App

## 1. Authentication

- **No real JWT validation**: The mock JWT is a static string. In production, tokens must be validated server-side and rotated.
- **No secure storage**: Session token is stored in `SharedPreferences` (plain text). Must use `flutter_secure_storage` in production.
- **No biometric auth**: Login is a single-tap mock flow.

## 2. Data

- **All data is mocked**: No real network calls are made. The `_MockInterceptor` in `DioClient` intercepts all requests.
- **No pagination**: Subject lists and notification lists load all records at once. With large datasets, this would cause performance issues.
- **Static mock cadet**: Only Arjun Menon's profile is supported. Multi-cadet selection is not implemented.

## 3. Offline & Sync

- **30% simulated failure rate**: The sync failure is random for demo purposes. In production, failures would be real network/server errors.
- **No background sync**: Sync only happens when the user taps "Sync Now". A production app would use `WorkManager` or `background_fetch` for periodic sync.
- **No conflict resolution**: If a note is edited on two devices, there is no merge strategy.
- **Hive not encrypted**: Note content is stored in plaintext. Production must use Hive encryption or a secure alternative.

## 4. Features Not Implemented

- Real quiz engine (placeholder snackbar only)
- Real flashcard engine (placeholder snackbar only)
- Practice test engine (placeholder snackbar only)
- AIRMAN AI integration (placeholder dialog only)
- Push notifications (FCM not integrated)
- Flight planning module
- Instructor-facing screens
- FTO admin views
- Dark/light theme toggle (dark only)

## 5. Testing

- Widget tests are not implemented (unit tests only)
- No integration tests
- No golden tests for UI regression

## 6. Platform

- Not tested on physical Android/iOS devices (simulator only during development)
- No APK build included (requires Android keystore setup)
- iPad/tablet layout not optimized
- No web/desktop layout optimization

## 7. Performance

- `flutter_animate` on list items may cause jank on low-end devices with large lists
- No lazy loading for logbook entries
- No image caching (no real images in this build)
