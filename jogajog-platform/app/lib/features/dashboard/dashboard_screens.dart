import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    final userName = store.currentUser?.name.split(' ').first ?? 'Rahim';
    return AppScreen(
        title: 'User Dashboard',
        role: UserRole.registeredUser,
        selectedIndex: 0,
        children: [
          AppHeroCard(
            title: 'Assalamu Alaikum, $userName',
            subtitle:
                'Your active QR products, recent scans, orders, and alerts are ready at a glance.',
            icon: Icons.dashboard_customize,
            actionLabel: 'Activate QR',
            onAction: () => Navigator.pushNamed(context, '/qr-activation'),
          ),
          const SizedBox(height: AppSpacing.md),
          SummaryCard(
              title: 'Active QR products',
              value: '${store.activeQrCount}',
              icon: Icons.qr_code_2),
          SummaryCard(
              title: 'Total QR scans',
              value: '${store.totalQrScans}',
              icon: Icons.insights),
          SummaryCard(
              title: 'Open orders',
              value:
                  '${store.orders.where((o) => o.status != 'Delivered').length}',
              icon: Icons.receipt_long),
          SummaryCard(
              title: 'Unread alerts',
              value: '${store.unreadNotifications}',
              icon: Icons.notifications_active),
          const SectionHeader(title: 'Quick actions'),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            QuickActionCard(
                icon: Icons.qr_code_2,
                title: 'Manage QR',
                subtitle: 'View, activate, and update QR profiles.',
                onTap: () => Navigator.pushNamed(context, '/my-qr-codes')),
            QuickActionCard(
                icon: Icons.analytics_outlined,
                title: 'Scan analytics',
                subtitle: 'Review scan count and latest activity.',
                onTap: () => Navigator.pushNamed(context, '/qr-analytics')),
            QuickActionCard(
                icon: Icons.receipt_long,
                title: 'Track orders',
                subtitle: 'Check purchase and delivery progress.',
                onTap: () => Navigator.pushNamed(context, '/orders')),
            QuickActionCard(
                icon: Icons.notifications_active_outlined,
                title: 'Notifications',
                subtitle: 'Read account and service updates.',
                onTap: () => Navigator.pushNamed(context, '/notifications')),
          ]),
          const SizedBox(height: AppSpacing.md),
          const InfoPanel(
              icon: Icons.verified_user_outlined,
              title: 'Profile ready',
              message:
                  'Keep your phone, address, and emergency contact updated so QR viewers can reach the right person.'),
          SectionHeader(
              title: 'My QR codes',
              actionLabel: 'Manage',
              onAction: () => Navigator.pushNamed(context, '/my-qr-codes')),
          ...store.qrs.take(2).map((qr) => QRInfoCard(
              qr: qr,
              onTap: () => Navigator.pushNamed(context, '/qr-profile-edit'))),
        ]);
  }
}
