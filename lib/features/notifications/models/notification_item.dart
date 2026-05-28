enum NotificationType {
  flightReminder,
  studyReminder,
  ftoUpdate,
  instructorFeedback,
  syncStatus,
  general,
}

extension NotificationTypeX on NotificationType {
  static NotificationType fromKey(String key) {
    switch (key) {
      case 'flight_reminder':
        return NotificationType.flightReminder;
      case 'study_reminder':
        return NotificationType.studyReminder;
      case 'fto_update':
        return NotificationType.ftoUpdate;
      case 'instructor_feedback':
        return NotificationType.instructorFeedback;
      case 'sync_status':
        return NotificationType.syncStatus;
      default:
        return NotificationType.general;
    }
  }

  String get key {
    switch (this) {
      case NotificationType.flightReminder:
        return 'flight_reminder';
      case NotificationType.studyReminder:
        return 'study_reminder';
      case NotificationType.ftoUpdate:
        return 'fto_update';
      case NotificationType.instructorFeedback:
        return 'instructor_feedback';
      case NotificationType.syncStatus:
        return 'sync_status';
      case NotificationType.general:
        return 'general';
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime time;
  final bool isRead;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    required this.isRead,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        type: NotificationTypeX.fromKey(json['type'] as String),
        time: DateTime.parse(json['time'] as String),
        isRead: json['is_read'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.key,
        'time': time.toIso8601String(),
        'is_read': isRead,
      };

  NotificationItem copyWith({bool? isRead}) => NotificationItem(
        id: id,
        title: title,
        message: message,
        type: type,
        time: time,
        isRead: isRead ?? this.isRead,
      );
}
