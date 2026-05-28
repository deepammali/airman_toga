import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notes_service.dart';
import '../models/study_note.dart';

final notesServiceProvider = Provider<NotesService>((ref) => NotesService());

class NotesNotifier extends StateNotifier<AsyncValue<List<StudyNote>>> {
  final NotesService _service;

  NotesNotifier(this._service) : super(const AsyncValue.loading()) {
    loadNotes();
  }

  void loadNotes() {
    try {
      final notes = _service.getNotes();
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> saveNote({
    required String title,
    required String content,
    required String subject,
  }) async {
    try {
      final resp = await _service.saveNote(
        title: title,
        content: content,
        subject: subject,
      );
      if (resp.hasData) {
        loadNotes();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> syncNote(String noteId) async {
    // Optimistic update: show syncing
    _updateNoteStatus(noteId, SyncStatus.syncing);
    try {
      final resp = await _service.syncNote(noteId);
      if (resp.hasData) {
        loadNotes();
        return null; // success
      }
      _updateNoteStatus(noteId, SyncStatus.failed);
      return resp.error ?? 'Sync failed';
    } catch (e) {
      _updateNoteStatus(noteId, SyncStatus.failed);
      return e.toString();
    }
  }

  Future<void> deleteNote(String noteId) async {
    await _service.deleteNote(noteId);
    loadNotes();
  }

  void _updateNoteStatus(String noteId, SyncStatus status) {
    final current = state.valueOrNull ?? [];
    final updated = current.map((n) {
      if (n.id == noteId) return n.copyWith(syncStatus: status);
      return n;
    }).toList();
    state = AsyncValue.data(updated);
  }
}

final notesProvider = StateNotifierProvider<NotesNotifier, AsyncValue<List<StudyNote>>>((ref) {
  return NotesNotifier(ref.watch(notesServiceProvider));
});

final selectedSubjectForNoteProvider = StateProvider<String>((ref) => 'Meteorology');
