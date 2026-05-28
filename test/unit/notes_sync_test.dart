import 'package:flutter_test/flutter_test.dart';
import 'package:airman_toga/features/notes/models/study_note.dart';

void main() {
  group('StudyNote Sync Status Tests', () {
    final baseNote = StudyNote(
      id: 'note_001',
      title: 'Cumulonimbus Clouds',
      content: 'CB clouds are dangerous for aviation...',
      subject: 'Meteorology',
      syncStatus: SyncStatus.pendingSync,
      createdAt: DateTime(2026, 5, 28),
    );

    test('Initial sync status should be pendingSync', () {
      expect(baseNote.syncStatus, SyncStatus.pendingSync);
    });

    test('copyWith should update sync status to synced', () {
      final syncedNote = baseNote.copyWith(
        syncStatus: SyncStatus.synced,
        syncedAt: DateTime(2026, 5, 28, 10, 0),
      );
      expect(syncedNote.syncStatus, SyncStatus.synced);
      expect(syncedNote.syncedAt, isNotNull);
    });

    test('copyWith should update sync status to failed', () {
      final failedNote = baseNote.copyWith(syncStatus: SyncStatus.failed);
      expect(failedNote.syncStatus, SyncStatus.failed);
    });

    test('Failed sync note should retain original content', () {
      final failedNote = baseNote.copyWith(syncStatus: SyncStatus.failed);
      expect(failedNote.title, baseNote.title);
      expect(failedNote.content, baseNote.content);
      expect(failedNote.subject, baseNote.subject);
    });

    test('StudyNote fromJson/toJson roundtrip for StudyNote', () {
      final json = {
        'id': 'note_001',
        'title': 'Cumulonimbus Clouds',
        'content': 'CB clouds are dangerous for aviation.',
        'subject': 'Meteorology',
        'sync_status': 'pending_sync',
        'created_at': '2026-05-28T00:00:00.000',
        'synced_at': null,
      };

      final note = StudyNote.fromJson(json);
      expect(note.id, 'note_001');
      expect(note.syncStatus, SyncStatus.pendingSync);
      expect(note.syncedAt, isNull);

      final encoded = note.toJson();
      expect(encoded['id'], 'note_001');
      expect(encoded['sync_status'], 'pending_sync');
    });

    test('SyncStatus labels are correct', () {
      expect(SyncStatus.pendingSync.label, 'Pending Sync');
      expect(SyncStatus.syncing.label, 'Syncing');
      expect(SyncStatus.synced.label, 'Synced');
      expect(SyncStatus.failed.label, 'Failed');
    });
  });
}
