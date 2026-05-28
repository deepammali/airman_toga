import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/models/api_response.dart';
import '../../../core/storage/hive_service.dart';
import '../models/study_note.dart';

/// Manages offline study notes with Hive local storage + mock sync simulation.
/// POST /toga/study/notes
class NotesService {
  final _uuid = const Uuid();
  final _random = Random();

  /// Load all notes from local Hive storage
  List<StudyNote> getNotes() {
    try {
      final box = HiveService.notesBox;
      return box.values
          .map((raw) => StudyNote.fromJson(Map<String, dynamic>.from(raw)))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      throw StorageException.readFailed();
    }
  }

  /// Save a new note locally — must be saved before sync
  Future<ApiResponse<StudyNote>> saveNote({
    required String title,
    required String content,
    required String subject,
  }) async {
    if (title.trim().isEmpty || content.trim().isEmpty) {
      return ApiResponse.err('Title and content cannot be empty.');
    }
    try {
      final note = StudyNote(
        id: _uuid.v4(),
        title: title.trim(),
        content: content.trim(),
        subject: subject,
        syncStatus: SyncStatus.pendingSync,
        createdAt: DateTime.now(),
      );
      await HiveService.notesBox.put(note.id, note.toJson());
      return ApiResponse.ok(note);
    } catch (e) {
      return ApiResponse.err('Failed to save note locally.');
    }
  }

  /// Update an existing note's sync status in Hive
  Future<void> updateNoteSync(String id, SyncStatus status, {DateTime? syncedAt}) async {
    final box = HiveService.notesBox;
    final raw = box.get(id);
    if (raw == null) return;
    final note = StudyNote.fromJson(Map<String, dynamic>.from(raw))
        .copyWith(syncStatus: status, syncedAt: syncedAt);
    await box.put(id, note.toJson());
  }

  /// Simulate syncing a note to FastAPI backend.
  /// Simulates ~30% failure rate for demo purposes.
  Future<ApiResponse<StudyNote>> syncNote(String noteId) async {
    final box = HiveService.notesBox;
    final raw = box.get(noteId);
    if (raw == null) return ApiResponse.err('Note not found.');

    final note = StudyNote.fromJson(Map<String, dynamic>.from(raw));

    // Set to "syncing" first
    await updateNoteSync(noteId, SyncStatus.syncing);

    // Simulate network delay
    await Future.delayed(Duration(milliseconds: AppConstants.syncDelayMs));

    // Simulate failure
    final shouldFail = _random.nextInt(100) < AppConstants.syncFailProbability;
    if (shouldFail) {
      // Failed sync — keep local note, set failed status
      await updateNoteSync(noteId, SyncStatus.failed);
      return ApiResponse.err('Sync failed. Data saved locally.');
    }

    // Success — update local to synced
    final syncedAt = DateTime.now();
    await updateNoteSync(noteId, SyncStatus.synced, syncedAt: syncedAt);
    final updatedNote = note.copyWith(syncStatus: SyncStatus.synced, syncedAt: syncedAt);
    return ApiResponse.ok(updatedNote);
  }

  /// Delete a note from local storage
  Future<void> deleteNote(String id) async {
    await HiveService.notesBox.delete(id);
  }

  /// Sync all pending notes
  Future<Map<String, bool>> syncAllPending() async {
    final notes = getNotes()
        .where((n) => n.syncStatus == SyncStatus.pendingSync || n.syncStatus == SyncStatus.failed)
        .toList();
    final results = <String, bool>{};
    for (final note in notes) {
      try {
        await syncNote(note.id);
        results[note.id] = true;
      } catch (_) {
        results[note.id] = false;
      }
    }
    return results;
  }
}
