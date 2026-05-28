# Architecture — TOGA Flutter App

## 1. App Architecture

The app follows **Feature-Based Clean Architecture** with three layers per feature:

```
Feature
├── data/           (service — talks to API/storage)
├── models/         (Dart data classes with serialization)
├── presentation/   (Screens/Widgets)
└── providers/      (Riverpod state management)
```

**Data flow:**
```
UI → Provider (Riverpod) → Service → Dio (Mock/Real API)
                          ↓
                        Hive (local storage)
```

## 2. Folder Structure

See `README.md` for the full folder tree. Each feature is self-contained — `auth`, `dashboard`, `study`, `notes`, `logbook`, `notifications`.

## 3. State Management

**Riverpod** is chosen for:
- Compile-time safety (no `context.watch` misuse)
- `autoDispose` preventing memory leaks
- `family` providers for parameterized data (subject detail by ID)
- Clean separation from UI

Provider types used:
- `FutureProvider.autoDispose` — one-shot API calls
- `StateNotifierProvider` — mutable state machines (auth, notes, notifications)
- `StateProvider` — simple local UI state (filter, search term)
- `Provider` — derived state (filtered lists, unread count)

## 4. Layer Separation

| Layer | Responsibility |
|-------|---------------|
| Model | Data shape + serialization. No logic |
| Service | API calls / storage. Returns `ApiResponse<T>`. No UI |
| Provider | State management. Calls services. Exposes to UI |
| Screen | Reads providers. Triggers actions. No business logic |

## 5. Local Storage

**Hive** — used for offline notes:
- `study_notes` box stores `Map<String, dynamic>` (JSON)
- Keys are UUIDs
- `HiveService.init()` opens all boxes once at startup
- Notes persist across restarts; sync status updated in-place

**SharedPreferences** — session:
- Login flag + mock JWT
- In production: replaced with `flutter_secure_storage`

## 6. Error Handling

Three-tier error handling:
1. **Model layer** — `clamp()` for invalid numeric ranges
2. **Service layer** — returns `ApiResponse.err()` instead of throwing; only typed exceptions propagate
3. **UI layer** — `AsyncValue.when(loading, error, data)` pattern; `ErrorState` widget with retry; Snackbar feedback

## 7. Scaling to Instructor Workflows

To add instructor features:
1. Add `features/instructor/` following the same pattern
2. Role-based routing guard in GoRouter redirect
3. `InstructorDashboardService` using `/toga/instructor/*` endpoints
4. Riverpod providers scoped to instructor role
5. No changes needed to existing cadet code (clean separation)
