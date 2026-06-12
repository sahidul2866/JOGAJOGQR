import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class ProfileManagementScreen extends StatefulWidget {
  const ProfileManagementScreen({super.key});

  @override
  State<ProfileManagementScreen> createState() =>
      _ProfileManagementScreenState();
}

class _ProfileManagementScreenState extends State<ProfileManagementScreen> {
  late final nameController =
      TextEditingController(text: DemoStore.instance.currentUser?.name ?? '');
  late final phoneController =
      TextEditingController(text: DemoStore.instance.currentUser?.phone ?? '');
  late final emailController =
      TextEditingController(text: DemoStore.instance.currentUser?.email ?? '');
  final currentPasswordController = TextEditingController(text: 'secret123');
  final newPasswordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = DemoStore.instance.currentUser;
    return AppScreen(
        title: 'Profile',
        role: UserRole.registeredUser,
        selectedIndex: 4,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(children: [
                const CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.softGreenBackground,
                    child:
                        Icon(Icons.person, size: 46, color: AppColors.primary)),
                const SizedBox(height: AppSpacing.sm),
                Text(user?.name ?? 'Guest User',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpacing.xs),
                Text(user?.phone ?? 'Not logged in',
                    style: const TextStyle(color: AppColors.mutedText)),
                const SizedBox(height: AppSpacing.sm),
                const StatusBadge(label: 'Verified user', icon: Icons.verified),
              ]),
            ),
          ),
          const InfoPanel(
              icon: Icons.shield_outlined,
              title: 'Account information',
              message:
                  'Keep your contact and emergency details current so QR and service updates reach the right person.'),
          const SectionHeader(title: 'Personal information'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(children: [
                AppTextField(label: 'Full name', controller: nameController),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                    label: 'Phone number', controller: phoneController),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                    label: 'Email address', controller: emailController),
                const SizedBox(height: AppSpacing.md),
                const AppTextField(label: 'Emergency contact'),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(title: 'Vehicle information'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(children: [
                AppTextField(label: 'Vehicle registration number'),
                SizedBox(height: AppSpacing.md),
                AppTextField(label: 'Vehicle color'),
                SizedBox(height: AppSpacing.md),
                AppTextField(label: 'Parking or address note', maxLines: 2),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(title: 'Security'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(children: [
                const ListTile(
                  leading: CircleAvatar(
                      backgroundColor: AppColors.softGreenBackground,
                      child:
                          Icon(Icons.lock_outline, color: AppColors.primary)),
                  title: Text('Password and access'),
                  subtitle: Text(
                      'Change password and review login access from account settings.'),
                ),
                PasswordTextField(
                    label: 'Current password',
                    controller: currentPasswordController),
                const SizedBox(height: AppSpacing.md),
                PasswordTextField(
                    label: 'New password', controller: newPasswordController),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                    label: 'Change password',
                    onPressed: () {
                      DemoStore.instance.changePassword(
                          currentPasswordController.text,
                          newPasswordController.text);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(DemoStore.instance.lastMessage ??
                              'Password updated')));
                    }),
              ]),
            ),
          ),
          InfoPanel(
              icon: Icons.check_circle_outline,
              title: 'Profile status',
              message: DemoStore.instance.lastMessage ??
                  'Profile changes will be saved for this demo session.',
              accentColor: AppColors.success),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
              label: 'Save profile',
              onPressed: () {
                DemoStore.instance.updateProfile(
                    name: nameController.text,
                    phone: phoneController.text,
                    email: emailController.text);
                setState(() {});
              }),
          SecondaryButton(
              label: 'Cancel',
              onPressed: () => Navigator.pushNamed(context, '/dashboard')),
        ]);
  }
}
