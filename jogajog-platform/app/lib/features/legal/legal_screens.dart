import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_widgets.dart';

class LegalPagesScreen extends StatelessWidget {
  const LegalPagesScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const AppScreen(title: 'Legal & Information', children: [
        InfoPanel(
          icon: Icons.policy,
          title: 'Transparent policies',
          message:
              'Important company, privacy, refund, and contact information will be available here for users.',
        ),
        SectionHeader(title: 'Information pages'),
        Card(
            child: ListTile(
                leading: Icon(Icons.description),
                title: Text('Terms and Conditions'),
                subtitle: Text(
                    'Usage rules, customer responsibilities, and platform terms.'),
                trailing: Icon(Icons.chevron_right))),
        Card(
            child: ListTile(
                leading: Icon(Icons.privacy_tip),
                title: Text('Privacy Policy'),
                subtitle: Text(
                    'How Jogajog handles account, QR, order, and visitor data.'),
                trailing: Icon(Icons.chevron_right))),
        Card(
            child: ListTile(
                leading: Icon(Icons.currency_exchange),
                title: Text('Refund Policy'),
                subtitle: Text(
                    'Return, cancellation, and refund policy information.'),
                trailing: Icon(Icons.chevron_right))),
        Card(
            child: ListTile(
                leading: Icon(Icons.info),
                title: Text('About Us'),
                subtitle: Text(
                    'Jogajog is a Bangladesh-based QR, service, and security platform.'),
                trailing: Icon(Icons.chevron_right))),
        Card(
            child: ListTile(
                leading: Icon(Icons.contact_mail),
                title: Text('Contact Information'),
                subtitle:
                    Text('Official contact channels and company details.'),
                trailing: Icon(Icons.chevron_right))),
        InfoPanel(
            icon: Icons.verified_user,
            title: 'Trust and safety',
            message:
                'Legal pages are designed to build confidence before purchase, QR activation, or visitor use.',
            accentColor: AppColors.primary),
      ]);
}
