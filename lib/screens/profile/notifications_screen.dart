import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/utils/formatter.dart';

/// Notifications Screen
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Mock notification data
  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      type: 'booking',
      title: 'Booking Confirmed',
      message: 'Your booking for Bukit Tinagat Hill has been confirmed.',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: false,
    ),
    _NotificationItem(
      type: 'review',
      title: 'Review Approved',
      message: 'Your review for Tanjung Batu Beach has been approved.',
      time: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
    ),
    _NotificationItem(
      type: 'system',
      title: 'Welcome to TravelTawau!',
      message: 'Start exploring amazing destinations in Tawau.',
      time: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    _NotificationItem(
      type: 'booking',
      title: 'Booking Reminder',
      message: 'Your trip to Lucky Hills Camping is tomorrow!',
      time: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                for (var n in _notifications) {
                  n.isRead = true;
                }
              });
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.notifications_off,
                      size: 64, color: AppTheme.grey400),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'No Notifications',
                    style: AppTheme.h3.copyWith(color: AppTheme.grey600),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    'You\'re all caught up!',
                    style:
                        AppTheme.bodyMedium.copyWith(color: AppTheme.grey500),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: _notifications.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return _NotificationTile(
                  notification: notification,
                  onTap: () {
                    setState(() => notification.isRead = true);
                  },
                  onDismiss: () {
                    setState(() => _notifications.removeAt(index));
                  },
                );
              },
            ),
    );
  }
}

class _NotificationItem {
  final String type;
  final String title;
  final String message;
  final DateTime time;
  bool isRead;

  _NotificationItem({
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });
}

class _NotificationTile extends StatelessWidget {
  final _NotificationItem notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  IconData get _icon {
    switch (notification.type) {
      case 'booking':
        return Icons.calendar_today;
      case 'review':
        return Icons.star;
      case 'message':
        return Icons.message;
      default:
        return Icons.notifications;
    }
  }

  Color get _iconColor {
    switch (notification.type) {
      case 'booking':
        return AppTheme.primary;
      case 'review':
        return AppTheme.warning;
      case 'message':
        return AppTheme.secondary;
      default:
        return AppTheme.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('${notification.title}_${notification.time}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppTheme.spacing16),
        color: AppTheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: ListTile(
        onTap: onTap,
        tileColor:
            notification.isRead ? null : AppTheme.primary.withValues(alpha: 0.05),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(_icon, color: _iconColor, size: 22),
        ),
        title: Text(
          notification.title,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight:
                notification.isRead ? FontWeight.normal : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.message,
              style: AppTheme.bodySmall.copyWith(color: AppTheme.grey600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              Formatter.relativeTime(notification.time),
              style: AppTheme.caption,
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }
}
