# API Readiness — TOGA Flutter App

## 1. How the App Would Connect to FastAPI Backend

The app uses `Dio` as the HTTP client. `DioClient` is a singleton configured with:
- `baseUrl`: `https://api.airman.aero/v1`
- `connectTimeout`: 10 seconds
- `receiveTimeout`: 15 seconds
- `Content-Type: application/json`

To switch from mock to real backend:
```dart
// In DioClient._createDio(), remove this:
dio.interceptors.add(_MockInterceptor());

// And point to real server:
baseUrl: 'https://api.airman.aero/v1'
```

**Note on Latency:** The mock interceptor has been optimized to a rapid 150-200ms response time to ensure snappy UI testing while still rendering loading skeletons.

## 2. JWT Auth Handling

Current (mock):
- Login returns a hardcoded JWT stored in SharedPreferences
- `_AuthInterceptor` attaches `Authorization: Bearer <token>` to every request

Production plan:
- Use `flutter_secure_storage` for token storage
- `_AuthInterceptor` reads token from SecureStorage
- Token never exposed in logs

## 3. Refresh Token Handling

Production plan:
```dart
// In _ErrorInterceptor.onError:
if (statusCode == 401) {
  final newToken = await _authService.refreshToken();
  if (newToken != null) {
    // Retry original request with new token
    final retryOptions = err.requestOptions
      ..headers['Authorization'] = 'Bearer $newToken';
    handler.resolve(await _dio.fetch(retryOptions));
  } else {
    // Refresh failed — redirect to login
    ref.read(authProvider.notifier).logout();
  }
}
```

## 4. API Error Display

Errors flow: `Dio` → `_ErrorInterceptor` → `NetworkException` → `ApiResponse.err` → Riverpod `AsyncValue.error` → `ErrorState` widget.

Users see:
- `ErrorState` widget with retry button on screen-level errors
- `SnackBar` with message for action-level failures (e.g., sync failed)

## 5. Offline Notes Sync with Backend

Sync flow:
1. User writes note → saved to Hive with `SyncStatus.pendingSync`
2. User taps "Sync Now" → `NotesService.syncNote(id)` called
3. `syncNote` sets status to `syncing` → calls `POST /toga/study/notes`
4. On success: status set to `synced`, `syncedAt` recorded
5. On failure: status set to `failed` — **note is never deleted**
6. User can retry failed notes individually or via "Sync All"

## 6. Provider Caching Strategy

To prevent redundant API calls when navigating between tabs (which would cause UI flickering or unnecessary network load), the app utilizes Riverpod's `ref.keepAlive()` in key global providers:
- `dashboardProvider`: Caches the main dashboard stats and logbook totals globally.
- `studySubjectsProvider`: Caches the list of study subjects.

When data needs to be hard-refreshed, calling `ref.invalidate(dashboardProvider)` instantly clears the cache and triggers a fresh background fetch.

## 6. TOGA ↔ Skynet Sync

TOGA would sync to Skynet via a background sync endpoint:
```
POST /toga/skynet/sync
Body: { cadet_id, notes: [...], logbook: [...], progress: [...] }
```

Implementation plan:
- Background isolate runs sync every 15 minutes when online
- Queue stored in Hive (`sync_queue` box)
- Retry with exponential backoff on failure
- Conflict resolution: server timestamp wins
- Skynet acknowledges each record with a `skynet_id`

## Endpoint Map

| Operation | Endpoint |
|-----------|----------|
| Login | `POST /auth/login` |
| Get profile | `GET /toga/cadet/me` |
| Dashboard | `GET /toga/cadet/dashboard` |
| Study subjects | `GET /toga/study/subjects` |
| Subject detail | `GET /toga/study/subjects/{id}` |
| Save note | `POST /toga/study/notes` |
| Logbook summary | `GET /toga/logbook/summary` |
| Get notifications | `GET /toga/notifications` |
| Mark notification read | `PATCH /toga/notifications/{id}/read` |
| Skynet sync | `POST /toga/skynet/sync` |
