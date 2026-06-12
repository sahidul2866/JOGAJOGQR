import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../models/app_models.dart';
import '../state/demo_store.dart';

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
    final maxContentWidth = showRail ? 1180.0 : 760.0;
    final body = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              width < 420 ? AppSpacing.md : AppSpacing.lg,
              AppSpacing.md,
              width < 420 ? AppSpacing.md : AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              PageHeader(title: title, role: role),
              const SizedBox(height: AppSpacing.md),
              ...children,
            ],
          ),
        ),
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
          if (DemoStore.instance.isLoggedIn)
            IconButton(
              tooltip: 'Logout',
              onPressed: () {
                DemoStore.instance.logout();
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (_) => false);
              },
              icon: const Icon(Icons.logout),
            ),
          Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusBadge(label: role.label)),
        ],
      ),
      drawer: showRail ? null : AppDrawer(role: role),
      body: showRail
          ? Row(children: [
              SizedBox(
                  width: 260, child: AppDrawer(role: role, permanent: true)),
              Expanded(child: body),
            ])
          : body,
      bottomNavigationBar: role.canUseAdmin || role == UserRole.securityStaff
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex ?? 0,
              onDestinationSelected: (index) {
                const routes = [
                  '/home',
                  '/products',
                  '/my-qr-codes',
                  '/orders',
                  '/profile'
                ];
                Navigator.pushReplacementNamed(context, routes[index]);
              },
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(
                    icon: Icon(Icons.storefront_outlined), label: 'Shop'),
                NavigationDestination(icon: Icon(Icons.qr_code_2), label: 'QR'),
                NavigationDestination(
                    icon: Icon(Icons.receipt_long), label: 'Orders'),
                NavigationDestination(
                    icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
            ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.role});
  final String title;
  final UserRole role;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text('Jogajog ${role.label}',
                  style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
                color: AppColors.accent, shape: BoxShape.circle),
          ),
        ],
      );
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
      if (role != UserRole.publicUser)
        (Icons.dashboard, 'User Dashboard', '/dashboard'),
      if (role != UserRole.publicUser)
        (Icons.qr_code_2, 'My QR Codes', '/my-qr-codes'),
      if (role != UserRole.publicUser)
        (Icons.insights, 'QR Analytics', '/qr-analytics'),
      if (role.canManageSecurity)
        (Icons.fact_check, 'Visitor Logs', '/visitor-list'),
      if (role.canManageSecurity)
        (Icons.person_add_alt_1, 'Visitor Entry', '/visitor-entry'),
      if (role.canManageSecurity)
        (Icons.warning_amber, 'Emergency Alert', '/emergency-alert'),
      if (role.canUseAdmin)
        (Icons.admin_panel_settings, 'Admin Dashboard', '/admin'),
      if (role.canUseAdmin) (Icons.people, 'Users', '/admin/users'),
      if (role.canUseAdmin)
        (Icons.inventory_2, 'Products Admin', '/admin/products'),
      if (role.canUseAdmin) (Icons.category, 'Categories', '/admin/categories'),
      if (role.canUseAdmin)
        (Icons.receipt_long, 'Orders Admin', '/admin/orders'),
      if (role.canUseAdmin) (Icons.qr_code_2, 'QR Codes', '/admin/qr-codes'),
      if (role.canUseAdmin)
        (Icons.verified, 'QR Activation', '/admin/qr-activation'),
      if (role.canUseAdmin)
        (Icons.fact_check, 'Visitor Admin', '/admin/visitor-logs'),
      if (role.canUseAdmin)
        (Icons.security, 'Security Staff', '/admin/security-staff'),
      if (role.canUseAdmin)
        (Icons.notifications, 'Notifications Admin', '/admin/notifications'),
      if (role.canUseAdmin) (Icons.local_offer, 'Coupons', '/admin/coupons'),
      if (role.canUseAdmin) (Icons.image, 'Banners', '/admin/banners'),
      if (role.canUseAdmin) (Icons.bar_chart, 'Reports', '/admin/reports'),
      if (role.canUseAdmin) (Icons.settings, 'Settings', '/admin/settings'),
    ];
    return Drawer(
      backgroundColor: permanent ? AppColors.darkGreen : AppColors.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(children: [
              Icon(Icons.qr_code_2,
                  color: permanent ? Colors.white : AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Jogajog',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: permanent ? Colors.white : AppColors.text),
              ),
            ]),
            const SizedBox(height: AppSpacing.md),
            for (final item in items)
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                leading: Icon(item.$1,
                    color: permanent ? Colors.white : AppColors.primary),
                title: Text(item.$2,
                    style: TextStyle(
                        color: permanent ? Colors.white : AppColors.text,
                        fontWeight: FontWeight.w600)),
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
  Widget build(BuildContext context) =>
      FilledButton(onPressed: onPressed, child: Text(label));
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) =>
      OutlinedButton(onPressed: onPressed, child: Text(label));
}

class AppTextField extends StatelessWidget {
  const AppTextField(
      {super.key,
      required this.label,
      this.maxLines = 1,
      this.obscureText = false,
      this.controller,
      this.onChanged,
      this.keyboardType});
  final String label;
  final int maxLines;
  final bool obscureText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => TextField(
      controller: controller,
      maxLines: maxLines,
      obscureText: obscureText,
      onChanged: onChanged,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label));
}

class PasswordTextField extends StatefulWidget {
  const PasswordTextField(
      {super.key, this.label = 'Password', this.controller});
  final String label;
  final TextEditingController? controller;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: _obscureText,
        decoration: InputDecoration(
          labelText: widget.label,
          suffixIcon: IconButton(
            tooltip: _obscureText ? 'Show password' : 'Hide password',
            onPressed: () => setState(() => _obscureText = !_obscureText),
            icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off),
          ),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
        child: Row(children: [
          Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child:
                  Text(title, style: Theme.of(context).textTheme.titleMedium)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ]),
      );
}

class AppHeroCard extends StatelessWidget {
  const AppHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.darkGreen]),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: const [
            BoxShadow(
                color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const Spacer(),
              Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                      color: AppColors.accent, shape: BoxShape.circle)),
            ]),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(color: Colors.white, fontSize: 29)),
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle,
                style: const TextStyle(color: Colors.white, height: 1.45)),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary),
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ]),
        ),
      );
}

class InfoPanel extends StatelessWidget {
  const InfoPanel(
      {super.key,
      required this.icon,
      required this.title,
      required this.message,
      this.accentColor = AppColors.primary});
  final IconData icon;
  final String title;
  final String message;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Card(
        color: accentColor.withValues(alpha: .06),
        child: ListTile(
          leading: Icon(icon, color: accentColor),
          title: Text(title),
          subtitle: Text(message),
        ),
      );
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.accentColor = AppColors.primary,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(icon, color: accentColor),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      );
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap, this.onAdd});
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                height: 118,
                decoration: BoxDecoration(
                  color: AppColors.lightGreenSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Center(
                    child: Icon(Icons.qr_code_2,
                        size: 48, color: AppColors.primary)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                Expanded(
                    child: Text(product.name,
                        style: Theme.of(context).textTheme.titleSmall)),
                StatusBadge(label: product.status),
              ]),
              Text(product.category,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                product.discountPrice == null
                    ? Formatters.taka(product.price)
                    : Formatters.taka(product.discountPrice!),
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary),
              ),
              if (product.discountPrice != null)
                Text(
                  Formatters.taka(product.price),
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Add to cart'))),
            ]),
          ),
        ),
      );
}

class CartItemTile extends StatelessWidget {
  const CartItemTile(
      {super.key,
      required this.product,
      required this.quantity,
      this.onIncrement,
      this.onDecrement,
      this.onRemove});
  final Product product;
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.lightGreenSurface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.qr_code_2,
                  color: AppColors.primary, size: 34),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(product.category,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                        Formatters.taka(product.discountPrice ?? product.price),
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800)),
                  ]),
            ),
            Column(children: [
              const Text('Qty', style: TextStyle(color: AppColors.mutedText)),
              const SizedBox(height: AppSpacing.xs),
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton.filledTonal(
                    onPressed: onDecrement,
                    icon: const Icon(Icons.remove, size: 16)),
                Text('$quantity',
                    style: Theme.of(context).textTheme.titleMedium),
                IconButton.filledTonal(
                    onPressed: onIncrement,
                    icon: const Icon(Icons.add, size: 16)),
              ]),
              TextButton.icon(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Remove')),
            ]),
          ]),
        ),
      );
}

class PriceSummaryCard extends StatelessWidget {
  const PriceSummaryCard({
    super.key,
    this.subtotal = 1998,
    this.discount = 100,
    this.deliveryCharge = 80,
  });

  final int subtotal;
  final int discount;
  final int deliveryCharge;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(children: [
            _PriceRow(label: 'Subtotal', value: Formatters.taka(subtotal)),
            _PriceRow(
                label: 'Coupon discount',
                value: '-${Formatters.taka(discount)}'),
            _PriceRow(
                label: 'Delivery charge',
                value: Formatters.taka(deliveryCharge)),
            const Divider(),
            _PriceRow(
                label: 'Total payable',
                value: Formatters.taka(
                    (subtotal - discount + deliveryCharge).clamp(0, 999999)),
                isTotal: true),
          ]),
        ),
      );
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(
      {required this.label, required this.value, this.isTotal = false});
  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontWeight:
                          isTotal ? FontWeight.w800 : FontWeight.w500))),
          Text(value,
              style: TextStyle(
                  color: isTotal ? AppColors.primary : AppColors.text,
                  fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600)),
        ]),
      );
}

class OrderTimelineStep extends StatelessWidget {
  const OrderTimelineStep(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.isDone,
      this.isLast = false});
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = isDone ? AppColors.success : AppColors.disabled;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        CircleAvatar(
            radius: 13,
            backgroundColor: color.withValues(alpha: .14),
            child: Icon(isDone ? Icons.check : Icons.more_horiz,
                size: 16, color: color)),
        if (!isLast) Container(width: 2, height: 42, color: AppColors.divider),
      ]),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    ]);
  }
}

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) =>
      StatusBadge(label: label, icon: Icons.local_shipping);
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.icon});
  final String label;
  final IconData? icon;

  Color _color() {
    final normalized = label.toLowerCase();
    if (normalized.contains('active') ||
        normalized.contains('paid') ||
        normalized.contains('delivered')) {
      return AppColors.success;
    }
    if (normalized.contains('pending') ||
        normalized.contains('processing') ||
        normalized.contains('inactive')) {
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
  const SummaryCard(
      {super.key,
      required this.title,
      required this.value,
      required this.icon});
  final String title;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: AppColors.softGreenBackground,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
                child:
                    Text(title, style: Theme.of(context).textTheme.bodyMedium)),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: AppColors.primary)),
          ]),
        ),
      );
}

class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 220,
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: AppColors.softGreenBackground,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd)),
                        child: Icon(icon, color: AppColors.primary),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios,
                          size: 16, color: AppColors.mutedText),
                    ]),
                    const SizedBox(height: AppSpacing.md),
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
            ),
          ),
        ),
      );
}

class QRInfoCard extends StatelessWidget {
  const QRInfoCard({super.key, required this.qr, this.onTap});
  final QRProfile qr;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                      color: AppColors.lightGreenSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                  child: const Icon(Icons.qr_code_2,
                      color: AppColors.primary, size: 34),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(qr.title,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(qr.serial,
                            style: Theme.of(context).textTheme.bodySmall),
                        Text(qr.type,
                            style: Theme.of(context).textTheme.bodySmall),
                      ]),
                ),
                StatusBadge(label: qr.isActive ? 'Active' : 'Inactive'),
              ]),
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(
                    child: _QrMetric(
                        icon: Icons.visibility_outlined,
                        label: 'Scans',
                        value: '${qr.scans}')),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: _QrMetric(
                        icon: Icons.access_time,
                        label: 'Last scan',
                        value: qr.lastScan)),
              ]),
            ]),
          ),
        ),
      );
}

class _QrMetric extends StatelessWidget {
  const _QrMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.softGreenBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      );
}

class VisitorInfoCard extends StatelessWidget {
  const VisitorInfoCard({super.key, required this.visitor, this.onTap});
  final VisitorLog visitor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const CircleAvatar(
                    backgroundColor: AppColors.softGreenBackground,
                    child: Icon(Icons.person, color: AppColors.primary)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(visitor.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(visitor.phone,
                            style: Theme.of(context).textTheme.bodySmall),
                        Text(visitor.destination,
                            style: Theme.of(context).textTheme.bodySmall),
                      ]),
                ),
                StatusBadge(label: visitor.status),
              ]),
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(
                    child: _VisitorMetric(
                        icon: Icons.login, label: 'In', value: visitor.timeIn)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: _VisitorMetric(
                        icon: Icons.logout,
                        label: 'Out',
                        value: visitor.timeOut)),
              ]),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                const Icon(Icons.directions_car_outlined,
                    size: 18, color: AppColors.mutedText),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                    child: Text(visitor.vehicle,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall)),
              ]),
            ]),
          ),
        ),
      );
}

class _VisitorMetric extends StatelessWidget {
  const _VisitorMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.softGreenBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: AppSpacing.xs),
          Text('$label: ', style: Theme.of(context).textTheme.bodySmall),
          Expanded(
              child: Text(value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800))),
        ]),
      );
}

class SupportActionTile extends StatelessWidget {
  const SupportActionTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: CircleAvatar(
              backgroundColor: AppColors.softGreenBackground,
              child: Icon(icon, color: AppColors.primary)),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.open_in_new),
        ),
      );
}

class NotificationTile extends StatelessWidget {
  const NotificationTile(
      {super.key,
      required this.title,
      required this.message,
      required this.icon,
      this.time,
      this.isRead = true});
  final String title;
  final String message;
  final IconData icon;
  final String? time;
  final bool isRead;

  @override
  Widget build(BuildContext context) => Card(
        color: isRead ? AppColors.surface : AppColors.softGreenBackground,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor:
                (isRead ? AppColors.primary : AppColors.accent).withValues(
              alpha: .12,
            ),
            child: Icon(icon,
                color: isRead ? AppColors.primary : AppColors.accent),
          ),
          title: Row(children: [
            Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontWeight:
                            isRead ? FontWeight.w700 : FontWeight.w900))),
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: AppColors.accent, shape: BoxShape.circle),
              ),
          ]),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(message),
              if (time != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(time!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ]),
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget(
      {super.key,
      required this.title,
      required this.message,
      this.icon = Icons.inbox_outlined});
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        color: title.toLowerCase().contains('error') ||
                message.toLowerCase().contains('urgent')
            ? AppColors.softRedBackground
            : AppColors.surface,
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
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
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
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const EmptyStateWidget(
          title: 'No records',
          message: 'Records will appear here after data is added.');
    }
    return Card(
      child: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor:
                WidgetStateProperty.all(AppColors.lightGreenSurface),
            dividerThickness: 1,
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Details')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Actions'))
            ],
            rows: rows
                .map((row) => DataRow(cells: [
                      DataCell(Text(row[0])),
                      DataCell(Text(row[1])),
                      DataCell(StatusBadge(label: row[2])),
                      const DataCell(Row(children: [
                        IconButton(
                            tooltip: 'View',
                            onPressed: null,
                            icon: Icon(Icons.visibility)),
                        IconButton(
                            tooltip: 'Edit',
                            onPressed: null,
                            icon: Icon(Icons.edit)),
                        IconButton(
                            tooltip: 'Disable',
                            onPressed: null,
                            icon: Icon(Icons.block)),
                        IconButton(
                            tooltip: 'Delete',
                            onPressed: null,
                            icon: Icon(Icons.delete)),
                      ])),
                    ]))
                .toList(),
          ),
        ),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            Expanded(child: Text('Showing 1-3 of 24')),
            Icon(Icons.chevron_left),
            SizedBox(width: AppSpacing.sm),
            Text('Page 1'),
            SizedBox(width: AppSpacing.sm),
            Icon(Icons.chevron_right),
          ]),
        ),
      ]),
    );
  }
}
