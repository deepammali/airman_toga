# TOGA — AI-Powered Pilot Learning App

> **AIRMAN Aeronautics Pvt. Ltd.** | Flutter Developer Intern Assessment

---

## 1. Project Overview

TOGA is a mobile application for aviation cadets on the AIRMAN platform. This Flutter module implements the **TOGA Cadet Mobile Module** — a production-grade app covering cadet authentication, study progress tracking, offline note-taking with sync simulation, logbook management, and notifications.

---

## 2. Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter (Dart) |
| State Management | Riverpod (StateNotifier + FutureProvider) |
| Navigation | GoRouter (ShellRoute with bottom nav) |
| Local Storage | Hive Flutter |
| Session Storage | SharedPreferences |
| Secure Storage | flutter_secure_storage (AES-256 Key Generation) |
| HTTP Client | Dio (with mock interceptor) |
| Video Player | youtube_player_flutter |
| UI Animations | flutter_animate |
| Progress UI | percent_indicator |
| Fonts | Google Fonts — Inter |
| ID Generation | uuid |

---

## 3. State Management

**Riverpod** is used throughout. Pattern:

- `FutureProvider.autoDispose` — for API data (dashboard, subjects, logbook)
- `StateNotifierProvider` — for mutable state (auth, notes, notifications)
- `StateProvider` — for simple UI state (filter, search)
- `Provider` — for derived/computed values (filtered subjects, unread count)

---

## 4. Folder Structure

```
lib/
  main.dart                        # App entry point
  core/
    constants/app_constants.dart   # Routes, keys, config
    theme/app_theme.dart           # Dark aviation theme
    errors/app_exception.dart      # Typed exceptions
    network/dio_client.dart        # Dio + mock interceptor
    storage/hive_service.dart      # Hive initialization
    router/app_router.dart         # GoRouter config
    models/api_response.dart       # Generic API response
  features/
    auth/
      data/auth_service.dart
      models/cadet_profile.dart
      presentation/login_screen.dart
      providers/auth_provider.dart
    dashboard/
      data/dashboard_service.dart
      models/dashboard_data.dart
      presentation/dashboard_screen.dart
      providers/dashboard_provider.dart
    study/
      data/study_service.dart
      models/study_subject.dart
      presentation/study_subjects_screen.dart
      presentation/subject_detail_screen.dart
      providers/study_provider.dart
    notes/
      data/notes_service.dart
      models/study_note.dart
      presentation/notes_screen.dart
      providers/notes_provider.dart
    logbook/
      data/logbook_service.dart
      models/logbook_entry.dart
      presentation/logbook_screen.dart
      providers/logbook_provider.dart
    notifications/
      data/notification_service.dart
      models/notification_item.dart
      presentation/notifications_screen.dart
      providers/notifications_provider.dart
  shared/
    widgets/
      app_button.dart
      status_badge.dart
      loading_state.dart
      empty_state.dart
      error_state.dart
      progress_card.dart
      main_scaffold.dart
test/
  unit/
    study_progress_test.dart
    notes_sync_test.dart
    notification_test.dart
  widget_test.dart
docs/
  architecture.md
  api-readiness.md
  ai-usage-disclosure.md
  known-limitations.md
```

---

## 5. Setup Instructions

### Prerequisites
- Flutter SDK ≥ 3.5.0
- Dart ≥ 3.5.0
- Android Studio / Xcode (for device targets)

### Install
```bash
cd airman_toga
flutter pub get
```

---

## 6. How to Run

```bash
# Run on connected device / simulator
flutter run

# Run on specific platform
flutter run -d android
flutter run -d ios
flutter run -d chrome
```

---

## 7. How to Run Tests

```bash
# All tests
flutter test

# Specific test file
flutter test test/unit/study_progress_test.dart
flutter test test/unit/notes_sync_test.dart
flutter test test/unit/notification_test.dart
```

---

## 8. Mock Data Explanation

All API data is provided by `DioClient`'s `_MockInterceptor`. This class:
- Intercepts all outgoing requests
- Adds a lightning-fast 150–200ms artificial delay (optimized for rapid UI testing)
- Returns typed mock JSON matching the FastAPI schema
- Is entirely swappable — remove the interceptor and point `baseUrl` to the real backend

Mock cadet: **Arjun Menon**, PPL Cadet, AIRMAN Flight Academy, Chennai.

---

## 9. Local Storage Explanation

**Hive** is used for offline study notes and logbook storage:
- Box: `logbook_entries` — secured with `HiveAesCipher` using a 256-bit encryption key dynamically generated and stored via `flutter_secure_storage`.
- Box: `study_notes` — stores notes as JSON maps keyed by UUID.
- Notes and logbook entries survive app restart (written before any sync attempt).
- Sync status is updated in-place — failed sync never deletes data.
- Boxes opened once at app startup via `HiveService.init()`.

**SharedPreferences & Secure Storage** stores:
- `is_logged_in` — boolean session flag.
- `mock_jwt_token` — simulated JWT token.
- `quiz_score_{id}` — persistent state caching for completed quizzes.
- `flutter_secure_storage` is integrated to securely hold the Hive encryption key.

---

## 10. API Readiness

The app is structured as if connecting to a real FastAPI backend:

- **Services** make calls via `DioClient.instance` — a configured `Dio` instance
- **Repositories** are service classes — no UI code inside
- **Models** have `fromJson`/`toJson` for direct API response parsing
- **Auth** stores a Bearer token and attaches it via `_AuthInterceptor`
- **Endpoint map** in `AppConstants` and `_MockInterceptor` matches the spec

To connect to the real backend:
1. Remove `_MockInterceptor` from `DioClient._createDio()`
2. Update `AppConstants.apiBase` to `https://api.airman.aero/v1`
3. Replace SharedPreferences token storage with `flutter_secure_storage`


