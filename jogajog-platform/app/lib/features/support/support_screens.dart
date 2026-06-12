import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_widgets.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const AppScreen(title: 'Support', children: [
        InfoPanel(
            icon: Icons.support_agent,
            title: 'How can we help?',
            message:
                'Choose a support channel or review common questions before contacting Jogajog.'),
        SectionHeader(title: 'Support shortcuts'),
        SupportActionTile(
            icon: Icons.call,
            title: 'Call support',
            subtitle: AppConstants.supportPhone),
        SupportActionTile(
            icon: Icons.chat,
            title: 'WhatsApp support',
            subtitle: AppConstants.supportWhatsApp),
        SupportActionTile(
            icon: Icons.email,
            title: 'Email support',
            subtitle: AppConstants.supportEmail),
        InfoPanel(
            icon: Icons.chat,
            title: 'WhatsApp first support',
            message:
                'For QR activation and order questions, WhatsApp support is usually fastest.'),
        SizedBox(height: AppSpacing.md),
        SectionHeader(title: 'FAQ'),
        Card(
            child: ListTile(
                title: Text('How do I activate a QR?'),
                subtitle: Text(
                    'Open My QR Codes and enter the printed serial number.'))),
        Card(
            child: ListTile(
                title: Text('Can I update emergency contact?'),
                subtitle: Text(
                    'Profile forms are ready; backend save will be added later.'))),
        Card(
            child: ListTile(
                title: Text('How do I track an order?'),
                subtitle: Text(
                    'Open Orders to see processing, shipped, and delivered status.'))),
      ]);
}

class SocialFollowScreen extends StatelessWidget {
  const SocialFollowScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const AppScreen(title: 'Follow Jogajog', children: [
        InfoPanel(
            icon: Icons.campaign,
            title: 'Join the Jogajog community',
            message:
                'Follow official channels and participate in launch campaigns.'),
        SectionHeader(title: 'Official channels'),
        SupportActionTile(
            icon: Icons.facebook,
            title: 'Facebook',
            subtitle: 'Official page link placeholder'),
        SupportActionTile(
            icon: Icons.video_library,
            title: 'YouTube',
            subtitle: 'Official channel link placeholder'),
        SupportActionTile(
            icon: Icons.camera_alt,
            title: 'Instagram and TikTok',
            subtitle: 'Social page placeholders'),
        SectionHeader(title: 'Campaign participation'),
        SupportActionTile(
            icon: Icons.share,
            title: 'Campaign participation',
            subtitle:
                'WhatsApp group sharing and screenshot submission placeholder'),
        InfoPanel(
            icon: Icons.verified,
            title: 'Official links only',
            message:
                'Use official Jogajog pages for offers, updates, and announcements.'),
      ]);
}
