import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/mock/mock_data.dart';
import '../../shared/widgets/app_widgets.dart';

class PublicHomeScreen extends StatelessWidget {
  const PublicHomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      AppScreen(title: 'Jogajog', selectedIndex: 0, children: [
        AppHeroCard(
          title: 'Jogajog digital safety for everyday life',
          subtitle:
              'Buy smart QR products, activate secure profiles, get scan alerts, and manage visitor records with confidence.',
          icon: Icons.verified_user,
          actionLabel: 'Explore products',
          onAction: () => Navigator.pushNamed(context, '/products'),
        ),
        const SizedBox(height: AppSpacing.md),
        const InfoPanel(
          icon: Icons.play_circle,
          title: 'New to Jogajog?',
          message:
              'Watch a short demo to understand QR activation, emergency contact, and visitor security workflows.',
        ),
        const SectionHeader(title: 'Important services'),
        const Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              SizedBox(
                  width: 170,
                  child: FeatureTile(
                      icon: Icons.qr_code_scanner,
                      title: 'QR scanner',
                      message: 'Scan Jogajog QR codes quickly.')),
              SizedBox(
                  width: 170,
                  child: FeatureTile(
                      icon: Icons.notifications_active,
                      title: 'Smart alerts',
                      message: 'Receive QR, order, and security updates.')),
              SizedBox(
                  width: 170,
                  child: FeatureTile(
                      icon: Icons.security,
                      title: 'Visitor security',
                      message: 'Designed for apartments and offices.')),
              SizedBox(
                  width: 170,
                  child: FeatureTile(
                      icon: Icons.support_agent,
                      title: 'Support',
                      message: 'Call, WhatsApp, or email support.')),
            ]),
        SectionHeader(
            title: 'Featured products',
            actionLabel: 'View all',
            onAction: () => Navigator.pushNamed(context, '/products')),
        ...MockData.products.take(3).map((p) => ProductCard(
            product: p,
            onTap: () => Navigator.pushNamed(context, '/product-details'))),
        const InfoPanel(
            icon: Icons.campaign,
            title: 'Launch promotion',
            message:
                'Follow Jogajog and join referral campaigns through WhatsApp and social media.',
            accentColor: AppColors.accent),
        const SectionHeader(title: 'Local service marketplace'),
        ...MockData.services.map((service) => Card(
              child: ListTile(
                leading: const Icon(Icons.handyman),
                title: Text(service.name),
                subtitle:
                    Text('${service.category} | Rating ${service.rating}'),
                trailing: const Icon(Icons.chat),
              ),
            )),
        const SectionHeader(title: 'Quick actions'),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          ActionChip(
              avatar: const Icon(Icons.play_circle),
              label: const Text('Watch demo'),
              onPressed: () => Navigator.pushNamed(context, '/demo')),
          ActionChip(
              avatar: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR'),
              onPressed: () => Navigator.pushNamed(context, '/qr-scanner')),
          ActionChip(
              avatar: const Icon(Icons.support_agent),
              label: const Text('Support'),
              onPressed: () => Navigator.pushNamed(context, '/support')),
          ActionChip(
              avatar: const Icon(Icons.favorite),
              label: const Text('Follow'),
              onPressed: () => Navigator.pushNamed(context, '/social-follow')),
          ActionChip(
              avatar: const Icon(Icons.policy),
              label: const Text('Legal'),
              onPressed: () => Navigator.pushNamed(context, '/legal')),
        ]),
      ]);
}

class DemoVideoScreen extends StatelessWidget {
  const DemoVideoScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      AppScreen(title: 'Watch Demo', children: [
        AppHeroCard(
          title: 'See how Jogajog works',
          subtitle:
              'A guided preview for QR products, scan alerts, order tracking, and visitor security.',
          icon: Icons.play_circle,
          actionLabel: 'Start demo',
          onAction: () {},
        ),
        const SizedBox(height: AppSpacing.md),
        const AspectRatio(
          aspectRatio: 16 / 9,
          child: Card(
            child: Center(
                child: Icon(Icons.play_circle,
                    size: 78, color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const InfoPanel(
            icon: Icons.video_library,
            title: 'Demo video placeholder',
            message:
                'This area is ready for a YouTube embed or external video link.'),
        const SectionHeader(title: 'Demo highlights'),
        const FeatureTile(
            icon: Icons.qr_code_2,
            title: 'QR activation',
            message: 'Learn how users activate a printed Jogajog QR serial.'),
        const FeatureTile(
            icon: Icons.notifications,
            title: 'Scan notifications',
            message: 'See how scan and order alerts will appear.'),
        const FeatureTile(
            icon: Icons.security,
            title: 'Security workflow',
            message:
                'Preview visitor entry, checkout, and emergency alert flow.'),
      ]);
}
