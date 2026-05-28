# AI Usage Disclosure — TOGA Flutter App

## 1. Did you use AI tools? If yes, where?

Yes. **Antigravity AI (Gemini)** was used as a coding assistant throughout this assessment.

## 2. What did AI generate?

- Boilerplate model classes with `fromJson`/`toJson`
- Mock data JSON structures in `DioClient._MockInterceptor`
- Riverpod provider patterns (FutureProvider, StateNotifierProvider)
- Error state widget structure
- Test scaffolding

## 3. What was manually reviewed or changed?

- All business logic rules (progress clamping, sync status transitions)
- State management flow design decisions
- Screen layout and UX decisions
- Router guard logic (auth redirect)
- Mock sync failure simulation (30% rate)
- All imports and dependency wiring
- Color palette and design system values

## 4. Which AI-generated suggestion was rejected and why?

The AI initially suggested using `Provider` package for state management. This was rejected in favor of **Riverpod** because:
- Riverpod offers compile-time safety
- `autoDispose` is built-in (no manual disposal)
- `family` providers are cleaner for parameterized data
- Better for scaling to instructor workflows

## 5. Which part of the project was personally designed?

- The feature-based folder structure layout
- The dark aviation theme color palette (navy + gold)
- The sync simulation logic (save-before-sync, never-delete-on-fail rules)
- The ShellRoute navigation architecture with bottom nav
- The mock interceptor pattern for API readiness

## 6. Which part are you least confident about?

The Hive storage implementation — particularly around concurrent write safety when multiple notes are synced simultaneously. The current implementation processes notes sequentially in `syncAllPending()`, which avoids race conditions but is slower than parallel sync.

## 7. Explain the Login Screen line by line

```dart
class LoginScreen extends ConsumerStatefulWidget {
  // ConsumerStatefulWidget — a StatefulWidget that can access Riverpod providers
```

- `_loginAsCadet()`: calls `ref.read(authProvider.notifier).login(...)` — reads the `AuthNotifier` and calls login
- On success: `context.go(AppConstants.routeDashboard)` navigates using GoRouter
- On failure: shows a SnackBar error message
- `_buildCadetCard()`: displays the mock cadet info (name, course, FTO, instructor, base)
- `_buildBrand()`: TOGA logo mark with gradient, company name

## 8. Explain the Notes Sync State Flow line by line

```dart
// In _NoteCardState._sync():
setState(() => _isSyncing = true);            // Show loading UI
final error = await ref
  .read(notesProvider.notifier)
  .syncNote(widget.note.id);                 // Call the provider

// In NotesNotifier.syncNote():
_updateNoteStatus(noteId, SyncStatus.syncing); // Optimistic update
final resp = await _service.syncNote(noteId);  // Call service
// On success:
loadNotes();                                   // Reload from Hive
return null;                                   // null = success
// On failure:
_updateNoteStatus(noteId, SyncStatus.failed);  // Revert to failed
return e.toString();                           // Return error message
```

## 9. Explain StudySubject fromJson/toJson

```dart
factory StudySubject.fromJson(Map<String, dynamic> json) => StudySubject(
  id: json['id'] as String,             // Direct cast — String
  subject: json['subject'] as String,    // Direct cast — String
  progress: (json['progress'] as num).toInt(), // num → int (handles int or double from JSON)
  lessonsCompleted: (json['lessons_completed'] as num).toInt(),
  totalLessons: (json['total_lessons'] as num).toInt(),
  quizScore: (json['quiz_score'] as num).toInt(),
  // Optional fields:
  colorHex: json['color_hex'] as String?,     // Nullable cast
  chapters: (json['chapters'] as List<dynamic>?)
    ?.map((e) => Chapter.fromJson(e as Map<String, dynamic>))
    .toList() ?? [], // Map each chapter, fallback to empty list
);
```

In the constructor, `progress` is assigned to `_progress = progress.clamp(0, 100)` — enforcing the 0-100 business rule.

`toJson()` uses `_progress` (the clamped value), not the original input.

## 10. What would break first if 10,000 cadets used this app?

**The mock API layer** — `_MockInterceptor` is in-memory and single-threaded. With real traffic:

1. **Server**: FastAPI without connection pooling would bottleneck at concurrent requests
2. **Database**: `GET /toga/cadet/dashboard` without DB indexing on `cadet_id` would slow down
3. **Notifications**: Polling-based approach (GET on every load) would create 10,000 × N requests/minute — needs WebSocket or FCM push
4. **Hive on device**: Notes box without pagination would load all notes into memory
5. **Sync queue**: `syncAllPending()` runs sequentially — with many notes, this would timeout

**Priority fix**: Move to server-sent events or FCM for notifications, add DB indexes, implement paginated note loading.
