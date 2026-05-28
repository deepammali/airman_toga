import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../models/notification_item.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredNotificationsProvider);
    final filterMode = ref.watch(notifFilterProvider);

    return Scaffold(
      backgroundColor: AppTheme.navyDark,
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text(
              'Mark all read',
              style: TextStyle(fontSize: 12, color: AppTheme.gold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          _FilterBar(filterMode: filterMode),

          // List
          Expanded(
            child: filtered.when(
              loading: () => const LoadingState(message: 'Loading notifications...'),
              error: (e, _) => ErrorState(
                message: e.toString(),
                onRetry: () => ref.read(notificationsProvider.notifier).load(),
              ),
              data: (notifications) {
                if (notifications.isEmpty) {
                  return EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'No notifications',
                    subtitle: filterMode == NotifFilter.unread
                        ? 'All caught up! No unread notifications.'
                        : 'No notifications yet.',
                  );
                }
                return RefreshIndicator(
                  color: AppTheme.gold,
                  backgroundColor: AppTheme.navyCard,
                  onRefresh: () async => ref.read(notificationsProvider.notifier).load(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _NotificationCard(
                      notification: notifications[i],
                      index: i,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends ConsumerWidget {
  final NotifFilter filterMode;

  const _FilterBar({required this.filterMode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      color: AppTheme.navyDark,
      child: Row(
        children: [
          _Tab(
            label: 'All',
            isSelected: filterMode == NotifFilter.all,
            onTap: () => ref.read(notifFilterProvider.notifier).state = NotifFilter.all,
          ),
          const SizedBox(width: 12),
          _Tab(
            label: 'Unread',
            isSelected: filterMode == NotifFilter.unread,
            onTap: () => ref.read(notifFilterProvider.notifier).state = NotifFilter.unread,
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.gold.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.gold : AppTheme.navyBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AppTheme.gold : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  final NotificationItem notification;
  final int index;

  const _NotificationCard({required this.notification, required this.index});

  IconData _typeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.flightReminder:
        return Icons.flight_takeoff_rounded;
      case NotificationType.studyReminder:
        return Icons.menu_book_rounded;
      case NotificationType.ftoUpdate:
        return Icons.business_rounded;
      case NotificationType.instructorFeedback:
        return Icons.person_rounded;
      case NotificationType.syncStatus:
        return Icons.cloud_sync_rounded;
      case NotificationType.general:
        return Icons.notifications_rounded;
    }
  }

  Color _typeColor(NotificationType type) {
    switch (type) {
      case NotificationType.flightReminder:
        return AppTheme.accentBlue;
      case NotificationType.studyReminder:
        return AppTheme.accentOrange;
      case NotificationType.ftoUpdate:
        return AppTheme.accentGreen;
      case NotificationType.instructorFeedback:
        return AppTheme.gold;
      case NotificationType.syncStatus:
        return AppTheme.accentBlue;
      case NotificationType.general:
        return AppTheme.textMuted;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _typeColor(notification.type);
    final isUnread = !notification.isRead;

    return GestureDetector(
      onTap: () {
        if (isUnread) {
          ref.read(notificationsProvider.notifier).markAsRead(notification.id);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUnread ? AppTheme.navyCard : AppTheme.navyMid,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUnread ? color.withOpacity(0.3) : AppTheme.navyBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_typeIcon(notification.type), size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppTheme.accentBlue, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: TextStyle(
                      fontSize: 12,
                      color: isUnread ? AppTheme.textSecondary : AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTime(notification.time),
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 60 * index), duration: 350.ms)
        .slideY(begin: 0.05, end: 0, delay: Duration(milliseconds: 60 * index));
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 1) return '${diff.inDays} days ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}
