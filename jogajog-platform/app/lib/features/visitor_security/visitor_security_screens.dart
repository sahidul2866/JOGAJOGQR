import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class VisitorEntryFormScreen extends StatelessWidget {
  const VisitorEntryFormScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Visitor Entry', role: UserRole.securityStaff, children: [
        AppTextField(label: 'Visitor name'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Age'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Address'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Phone number'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Vehicle registration number'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Destination type'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Destination details'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Visiting person'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Notes', maxLines: 3),
        Card(child: ListTile(leading: Icon(Icons.photo_camera), title: Text('Visitor photo placeholder'))),
        Card(child: ListTile(leading: Icon(Icons.directions_car), title: Text('Vehicle photo placeholder'))),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Submit entry'),
      ]);
}

class VisitorPhotoCaptureScreen extends StatelessWidget {
  const VisitorPhotoCaptureScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Capture Photo', role: UserRole.securityStaff, children: [
        AspectRatio(aspectRatio: 1, child: Card(child: Center(child: Icon(Icons.photo_camera, size: 96)))),
        Text('Camera capture placeholder.'),
      ]);
}

class VisitorListScreen extends StatelessWidget {
  const VisitorListScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'Visitor Logs', role: UserRole.securityStaff, children: [
        PrimaryButton(label: 'New visitor entry', onPressed: () => Navigator.pushNamed(context, '/visitor-entry')),
        SecondaryButton(label: 'Emergency alert', onPressed: () => Navigator.pushNamed(context, '/emergency-alert')),
        const SizedBox(height: AppSpacing.md),
        ...MockData.visitors.map((visitor) => InkWell(onTap: () => Navigator.pushNamed(context, '/visitor-details'), child: VisitorInfoCard(visitor: visitor))),
      ]);
}

class VisitorDetailsScreen extends StatelessWidget {
  const VisitorDetailsScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'Visitor Details', role: UserRole.securityStaff, children: [
        const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
        const ListTile(title: Text('Rahim Uddin'), subtitle: Text('Phone: +8801710000000\nDestination: Flat A-5\nSecurity staff: Guard Amin')),
        const ListTile(title: Text('Time in'), trailing: Text('10:10 AM')),
        const ListTile(title: Text('Time out'), trailing: Text('Pending')),
        const ListTile(title: Text('Entry status'), trailing: Text('Inside')),
        PrimaryButton(label: 'Checkout visitor', onPressed: () => Navigator.pushNamed(context, '/visitor-checkout')),
      ]);
}

class VisitorCheckoutScreen extends StatelessWidget {
  const VisitorCheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Visitor Checkout', role: UserRole.securityStaff, children: [
        Text('Confirm checkout and record automatic timestamp.'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Confirm checkout'),
      ]);
}

class EmergencyAlertScreen extends StatelessWidget {
  const EmergencyAlertScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Emergency Alert', role: UserRole.securityStaff, children: [
        AppTextField(label: 'Alert details', maxLines: 4),
        SizedBox(height: AppSpacing.md),
        Text('Push notification and admin escalation placeholder.'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Send alert'),
      ]);
}
