import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(
        title: 'Notifications',
        role: UserRole.registeredUser,
        children: [
          const InfoPanel(
              icon: Icons.notifications_active_outlined,
              title: 'Account notifications',
              message:
                  'Track QR scan alerts, order updates, service messages, and admin announcements.'),
          const SizedBox(height: AppSpacing.md),
          SummaryCard(
              title: 'Unread notifications',
              value: '${store.unreadNotifications}',
              icon: Icons.mark_email_unread_outlined),
          SummaryCard(
              title: 'Service updates',
              value: '${store.notifications.length}',
              icon: Icons.campaign_outlined),
          const SectionHeader(title: 'Notification inbox'),
          ...store.notifications.map((item) => NotificationTile(
                icon: item.isRead
                    ? Icons.notifications_none
                    : Icons.mark_email_unread,
                title: item.title,
                message: item.message,
                time: '${item.time} | ${item.isRead ? 'Read' : 'Unread'}',
                isRead: item.isRead,
              )),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(
              label: 'Mark all as read',
              onPressed: () {
                store.markNotificationsRead();
                setState(() {});
              }),
        ]);
  }
}
