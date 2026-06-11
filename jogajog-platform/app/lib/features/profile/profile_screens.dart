import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class ProfileManagementScreen extends StatelessWidget {
  const ProfileManagementScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Profile', role: UserRole.registeredUser, selectedIndex: 4, children: [
        CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Full name'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Phone number'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Emergency contact'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Vehicle registration number'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Save profile'),
      ]);
}
