import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

const _adminRows = [
  ['Rahim Uddin', 'rahim@example.com', 'Active'],
  ['Car QR eTag', 'Vehicle product', 'Published'],
  ['JJ-10024', 'Pending delivery order', 'Processing'],
];

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: 'Admin Dashboard', role: UserRole.admin, children: [
        const Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [
          SizedBox(width: 260, child: SummaryCard(title: 'Total Users', value: '1,248', icon: Icons.people)),
          SizedBox(width: 260, child: SummaryCard(title: 'Total Orders', value: '342', icon: Icons.receipt_long)),
          SizedBox(width: 260, child: SummaryCard(title: 'Active QR Codes', value: '924', icon: Icons.qr_code_2)),
          SizedBox(width: 260, child: SummaryCard(title: 'Today Visitors', value: '41', icon: Icons.fact_check)),
          SizedBox(width: 260, child: SummaryCard(title: 'Pending Orders', value: '18', icon: Icons.pending_actions)),
          SizedBox(width: 260, child: SummaryCard(title: 'Monthly QR Scans', value: '8,904', icon: Icons.insights)),
        ]),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: 'Recent platform activity', actionLabel: 'Reports', onAction: () => Navigator.pushNamed(context, '/admin/reports')),
        const AdminTable(rows: _adminRows),
        const SizedBox(height: AppSpacing.lg),
        const Card(
          child: ListTile(
            leading: Icon(Icons.verified_user),
            title: Text('Role-based permissions'),
            subtitle: Text('Admin and super admin screens live inside this same Flutter app. Backend RBAC will enforce access at API level.'),
          ),
        ),
      ]);
}

class AdminCrudScreen extends StatelessWidget {
  const AdminCrudScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => AppScreen(title: title, role: UserRole.admin, children: [
        Row(children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Create')),
        ]),
        const SizedBox(height: AppSpacing.md),
        const AppTextField(label: 'Search'),
        const SizedBox(height: AppSpacing.md),
        const Wrap(spacing: AppSpacing.sm, children: [
          FilterChip(label: Text('Active'), onSelected: null),
          FilterChip(label: Text('Pending'), onSelected: null),
          FilterChip(label: Text('Disabled'), onSelected: null),
        ]),
        const SizedBox(height: AppSpacing.md),
        const AdminTable(rows: _adminRows),
      ]);
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Reports', role: UserRole.admin, children: [
        SummaryCard(title: 'QR scans this month', value: '8,904', icon: Icons.bar_chart),
        SummaryCard(title: 'Orders this month', value: '342', icon: Icons.shopping_bag),
        SummaryCard(title: 'Visitors this month', value: '1,120', icon: Icons.fact_check),
        Card(child: ListTile(title: Text('Charts placeholder'), subtitle: Text('Backend report endpoints and charts will be connected later.'))),
      ]);
}

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Settings', role: UserRole.superAdmin, children: [
        AppTextField(label: 'Company name'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Support phone'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Payment gateway mode'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Save settings'),
      ]);
}
