enum SyncStatus { pendingSync, syncing, synced, failed }

extension SyncStatusX on SyncStatus {
  String get label {
    switch (this) {
      case SyncStatus.pendingSync:
        return 'Pending Sync';
      case SyncStatus.syncing:
        return 'Syncing';
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.failed:
        return 'Failed';
    }
  }

  String get key {
    switch (this) {
      case SyncStatus.pendingSync:
        return 'pending_sync';
      case SyncStatus.syncing:
        return 'syncing';
      case SyncStatus.synced:
        return 'synced';
      case SyncStatus.failed:
        return 'failed';
    }
  }

  static SyncStatus fromKey(String key) {
    switch (key) {
      case 'syncing':
        return SyncStatus.syncing;
      case 'synced':
        return SyncStatus.synced;
      case 'failed':
        return SyncStatus.failed;
      default:
        return SyncStatus.pendingSync;
    }
  }
}

class StudyNote {
  final String id;
  final String title;
  final String content;
  final String subject;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const StudyNote({
    required this.id,
    required this.title,
    required this.content,
    required this.subject,
    required this.syncStatus,
    required this.createdAt,
    this.syncedAt,
  });

  factory StudyNote.fromJson(Map<String, dynamic> json) => StudyNote(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        subject: json['subject'] as String,
        syncStatus: SyncStatusX.fromKey(json['sync_status'] as String),
        createdAt: DateTime.parse(json['created_at'] as String),
        syncedAt: json['synced_at'] != null
            ? DateTime.parse(json['synced_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'subject': subject,
        'sync_status': syncStatus.key,
        'created_at': createdAt.toIso8601String(),
        'synced_at': syncedAt?.toIso8601String(),
      };

  StudyNote copyWith({
    String? title,
    String? content,
    String? subject,
    SyncStatus? syncStatus,
    DateTime? syncedAt,
  }) =>
      StudyNote(
        id: id,
        title: title ?? this.title,
        content: content ?? this.content,
        subject: subject ?? this.subject,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt,
        syncedAt: syncedAt ?? this.syncedAt,
      );
}
