import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notification_service.dart';
import '../models/notification_item.dart';

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

enum NotifFilter { all, unread }

class NotificationsNotifier extends StateNotifier<AsyncValue<List<NotificationItem>>> {
  final NotificationService _service;

  NotificationsNotifier(this._service) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final resp = await _service.getNotifications();
      if (resp.hasData) {
        state = AsyncValue.data(resp.data!);
      } else {
        state = AsyncValue.error(resp.error ?? 'Unknown error', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String id) async {
    final current = state.valueOrNull ?? [];
    final index = current.indexWhere((n) => n.id == id);
    if (index == -1) return; // ID not found — do nothing
    final notif = current[index];
    final resp = await _service.markAsRead(notif);
    if (resp.hasData) {
      // Notifications marked as read stay read after navigation
      final updated = current.map((n) => n.id == id ? resp.data! : n).toList();
      state = AsyncValue.data(updated);
    }
  }

  Future<void> markAllRead() async {
    final current = state.valueOrNull ?? [];
    final unread = current.where((n) => !n.isRead).toList();
    // Mark all unread in parallel instead of sequentially
    await Future.wait(unread.map((n) => _service.markAsRead(n)));
    final updated = current.map((n) => n.copyWith(isRead: true)).toList();
    state = AsyncValue.data(updated);
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, AsyncValue<List<NotificationItem>>>((ref) {
  return NotificationsNotifier(ref.watch(notificationServiceProvider));
});

final notifFilterProvider = StateProvider<NotifFilter>((ref) => NotifFilter.all);

final filteredNotificationsProvider =
    Provider.autoDispose<AsyncValue<List<NotificationItem>>>((ref) {
  final all = ref.watch(notificationsProvider);
  final filter = ref.watch(notifFilterProvider);
  return all.whenData((list) {
    if (filter == NotifFilter.unread) {
      return list.where((n) => !n.isRead).toList();
    }
    return list;
  });
});

final unreadCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(notificationsProvider).valueOrNull ?? [];
  return notifs.where((n) => !n.isRead).length;
});
