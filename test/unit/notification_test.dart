import 'package:flutter_test/flutter_test.dart';
import 'package:airman_toga/features/notifications/models/notification_item.dart';

void main() {
  group('NotificationItem Read/Unread Tests', () {
    final notification = NotificationItem(
      id: 'notif_001',
      title: 'Upcoming Flight',
      message: 'Your navigation exercise is tomorrow.',
      type: NotificationType.flightReminder,
      time: DateTime(2026, 5, 28, 9, 0),
      isRead: false,
    );

    test('Initial notification is unread', () {
      expect(notification.isRead, false);
    });

    test('copyWith marks notification as read', () {
      final readNotif = notification.copyWith(isRead: true);
      expect(readNotif.isRead, true);
    });

    test('Marked as read notification should retain all fields', () {
      final readNotif = notification.copyWith(isRead: true);
      expect(readNotif.id, notification.id);
      expect(readNotif.title, notification.title);
      expect(readNotif.message, notification.message);
      expect(readNotif.type, notification.type);
      expect(readNotif.time, notification.time);
    });

    test('NotificationItem fromJson/toJson roundtrip', () {
      final json = {
        'id': 'notif_001',
        'title': 'Upcoming Flight',
        'message': 'Navigation exercise tomorrow.',
        'type': 'flight_reminder',
        'time': '2026-05-28T09:00:00.000Z',
        'is_read': false,
      };

      final notif = NotificationItem.fromJson(json);
      expect(notif.id, 'notif_001');
      expect(notif.type, NotificationType.flightReminder);
      expect(notif.isRead, false);

      final encoded = notif.toJson();
      expect(encoded['id'], 'notif_001');
      expect(encoded['type'], 'flight_reminder');
      expect(encoded['is_read'], false);
    });

    test('NotificationType fromKey maps correctly', () {
      expect(NotificationTypeX.fromKey('flight_reminder'), NotificationType.flightReminder);
      expect(NotificationTypeX.fromKey('study_reminder'), NotificationType.studyReminder);
      expect(NotificationTypeX.fromKey('fto_update'), NotificationType.ftoUpdate);
      expect(NotificationTypeX.fromKey('instructor_feedback'), NotificationType.instructorFeedback);
      expect(NotificationTypeX.fromKey('sync_status'), NotificationType.syncStatus);
      expect(NotificationTypeX.fromKey('unknown_type'), NotificationType.general);
    });
  });
}
