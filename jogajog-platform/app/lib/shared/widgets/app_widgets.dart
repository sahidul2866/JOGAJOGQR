import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../models/app_models.dart';

class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.title,
    required this.children,
    this.role = UserRole.publicUser,
    this.selectedIndex,
  });

  final String title;
  final List<Widget> children;
  final UserRole role;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showRail = width >= 900 && role.canUseAdmin;
    final body = SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: children,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
            icon: const Icon(Icons.notifications_outlined),
          ),
          Padding(padding: const EdgeInsets.only(right: 12), child: StatusBadge(label: role.label)),
        ],
      ),
      drawer: showRail ? null : AppDrawer(role: role),
      body: showRail
          ? Row(children: [
              SizedBox(width: 260, child: AppDrawer(role: role, permanent: true)),
              Expanded(child: body),
            ])
          : body,
      bottomNavigationBar: role.canUseAdmin || role == UserRole.securityStaff
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex ?? 0,
              onDestinationSelected: (index) {
                const routes = ['/home', '/products', '/my-qr-codes', '/orders', '/profile'];
                Navigator.pushReplacementNamed(context, routes[index]);
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
                NavigationDestination(icon: Icon(Icons.qr_code_2), label: 'QR'),
                NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orders'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
            ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.role, this.permanent = false});

  final UserRole role;
  final bool permanent;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String)>[
      (Icons.home, 'Home', '/home'),
      (Icons.storefront, 'Shop', '/products'),
      (Icons.shopping_cart, 'Cart', '/cart'),
      (Icons.receipt_long, 'Orders', '/orders'),
      (Icons.qr_code_scanner, 'QR Scanner', '/qr-scanner'),
      (Icons.support_agent, 'Support', '/support'),
      (Icons.share, 'Social Follow', '/social-follow'),
      (Icons.policy, 'Legal', '/legal'),
      if (role != UserRole.publicUser) (Icons.dashboard, 'User Dashboard', '/dashboard'),
      if (role != UserRole.publicUser) (Icons.qr_code_2, 'My QR Codes', '/my-qr-codes'),
      if (role != UserRole.publicUser) (Icons.insights, 'QR Analytics', '/qr-analytics'),
      if (role.canManageSecurity) (Icons.fact_check, 'Visitor Logs', '/visitor-list'),
      if (role.canManageSecurity) (Icons.person_add_alt_1, 'Visitor Entry', '/visitor-entry'),
      if (role.canManageSecurity) (Icons.warning_amber, 'Emergency Alert', '/emergency-alert'),
      if (role.canUseAdmin) (Icons.admin_panel_settings, 'Admin Dashboard', '/admin'),
      if (role.canUseAdmin) (Icons.people, 'Users', '/admin/users'),
      if (role.canUseAdmin) (Icons.inventory_2, 'Products Admin', '/admin/products'),
      if (role.canUseAdmin) (Icons.category, 'Categories', '/admin/categories'),
      if (role.canUseAdmin) (Icons.receipt_long, 'Orders Admin', '/admin/orders'),
      if (role.canUseAdmin) (Icons.qr_code_2, 'QR Codes', '/admin/qr-codes'),
      if (role.canUseAdmin) (Icons.verified, 'QR Activation', '/admin/qr-activation'),
      if (role.canUseAdmin) (Icons.fact_check, 'Visitor Admin', '/admin/visitor-logs'),
      if (role.canUseAdmin) (Icons.security, 'Security Staff', '/admin/security-staff'),
      if (role.canUseAdmin) (Icons.notifications, 'Notifications Admin', '/admin/notifications'),
      if (role.canUseAdmin) (Icons.local_offer, 'Coupons', '/admin/coupons'),
      if (role.canUseAdmin) (Icons.image, 'Banners', '/admin/banners'),
      if (role.canUseAdmin) (Icons.bar_chart, 'Reports', '/admin/reports'),
      if (role.canUseAdmin) (Icons.settings, 'Settings', '/admin/settings'),
    ];
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(children: [
              const Icon(Icons.qr_code_2, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text('Jogajog', style: Theme.of(context).textTheme.headlineSmall),
            ]),
            const SizedBox(height: AppSpacing.md),
            for (final item in items)
              ListTile(
                leading: Icon(item.$1),
                title: Text(item.$2),
                onTap: () => Navigator.pushReplacementNamed(context, item.$3),
              ),
          ],
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => FilledButton(onPressed: onPressed, child: Text(label));
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => OutlinedButton(onPressed: onPressed, child: Text(label));
}

class AppTextField extends StatelessWidget {
  const AppTextField({super.key, required this.label, this.maxLines = 1, this.obscureText = false});
  final String label;
  final int maxLines;
  final bool obscureText;
  @override
  Widget build(BuildContext context) => TextField(maxLines: maxLines, obscureText: obscureText, decoration: InputDecoration(labelText: label));
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
        if (actionLabel != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ]);
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});
  final Product product;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                height: 96,
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(8)),
                child: const Center(child: Icon(Icons.qr_code_2, size: 42, color: AppColors.primary)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(product.name, style: Theme.of(context).textTheme.titleSmall),
              Text(product.category),
              Text(product.discountPrice == null ? Formatters.taka(product.price) : '${Formatters.taka(product.discountPrice!)}  ${Formatters.taka(product.price)}'),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: () {}, child: const Text('Add to cart'))),
            ]),
          ),
        ),
      );
}

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => StatusBadge(label: label, icon: Icons.local_shipping);
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.icon});
  final String label;
  final IconData? icon;

  Color _color() {
    final normalized = label.toLowerCase();
    if (normalized.contains('active') || normalized.contains('paid') || normalized.contains('delivered')) {
      return AppColors.success;
    }
    if (normalized.contains('pending') || normalized.contains('processing') || normalized.contains('inactive')) {
      return AppColors.warning;
    }
    if (normalized.contains('disabled') || normalized.contains('failed')) {
      return AppColors.danger;
    }
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Chip(
      avatar: icon == null ? null : Icon(icon, size: 16, color: color),
      label: Text(label),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      backgroundColor: color.withValues(alpha: .1),
      side: BorderSide(color: color.withValues(alpha: .2)),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: [Icon(icon, color: AppColors.primary), const SizedBox(width: AppSpacing.md), Expanded(child: Text(title)), Text(value, style: Theme.of(context).textTheme.titleMedium)]),
        ),
      );
}

class QRInfoCard extends StatelessWidget {
  const QRInfoCard({super.key, required this.qr});
  final QRProfile qr;
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.qr_code_2, color: AppColors.primary),
          title: Text(qr.title),
          subtitle: Text('${qr.serial}\n${qr.type}'),
          trailing: StatusBadge(label: qr.isActive ? 'Active' : 'Inactive'),
        ),
      );
}

class VisitorInfoCard extends StatelessWidget {
  const VisitorInfoCard({super.key, required this.visitor});
  final VisitorLog visitor;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(visitor.name), subtitle: Text('${visitor.phone}\n${visitor.destination}'), trailing: Text(visitor.status)));
}

class SupportActionTile extends StatelessWidget {
  const SupportActionTile({super.key, required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.open_in_new),
        ),
      );
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.title, required this.message, required this.icon});
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: AppColors.secondary),
          title: Text(title),
          subtitle: Text(message),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key, required this.title, required this.message, this.icon = Icons.inbox_outlined});
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(children: [
            Icon(icon, size: 48, color: AppColors.mutedText),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(message, textAlign: TextAlign.center),
          ]),
        ),
      );
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.error_outline, color: AppColors.danger),
          title: const Text('Something went wrong'),
          subtitle: Text(message),
        ),
      );
}

class AdminTable extends StatelessWidget {
  const AdminTable({super.key, required this.rows});
  final List<List<String>> rows;
  @override
  Widget build(BuildContext context) => Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [DataColumn(label: Text('Name')), DataColumn(label: Text('Details')), DataColumn(label: Text('Status')), DataColumn(label: Text('Actions'))],
            rows: rows
                .map((row) => DataRow(cells: [
                      DataCell(Text(row[0])),
                      DataCell(Text(row[1])),
                      DataCell(StatusBadge(label: row[2])),
                      const DataCell(Row(children: [
                        IconButton(tooltip: 'View', onPressed: null, icon: Icon(Icons.visibility)),
                        IconButton(tooltip: 'Edit', onPressed: null, icon: Icon(Icons.edit)),
                        IconButton(tooltip: 'Disable', onPressed: null, icon: Icon(Icons.block)),
                        IconButton(tooltip: 'Delete', onPressed: null, icon: Icon(Icons.delete)),
                      ])),
                    ]))
                .toList(),
          ),
        ),
      );
}
