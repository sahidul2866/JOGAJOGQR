import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_widgets.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Support', children: [
        Card(child: ListTile(leading: Icon(Icons.call), title: Text('Call support'), subtitle: Text(AppConstants.supportPhone))),
        Card(child: ListTile(leading: Icon(Icons.chat), title: Text('WhatsApp support'), subtitle: Text(AppConstants.supportWhatsApp))),
        Card(child: ListTile(leading: Icon(Icons.email), title: Text('Email support'), subtitle: Text(AppConstants.supportEmail))),
        SizedBox(height: AppSpacing.md),
        Text('FAQ content placeholder.'),
      ]);
}

class SocialFollowScreen extends StatelessWidget {
  const SocialFollowScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Follow Jogajog', children: [
        Card(child: ListTile(leading: Icon(Icons.facebook), title: Text('Facebook'), subtitle: Text('Official page link placeholder'))),
        Card(child: ListTile(leading: Icon(Icons.video_library), title: Text('YouTube'), subtitle: Text('Official channel link placeholder'))),
        Card(child: ListTile(leading: Icon(Icons.share), title: Text('Campaign participation'), subtitle: Text('WhatsApp, TikTok, and influencer flow placeholder'))),
      ]);
}
