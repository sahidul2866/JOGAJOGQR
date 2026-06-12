import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/mock/mock_data.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class AdminLoginScreen extends StatelessWidget {
  const AdminLoginScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.darkGreen]),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.admin_panel_settings, size: 52),
                        const SizedBox(height: AppSpacing.md),
                        Text('Admin Login',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: AppSpacing.lg),
                        const AppTextField(label: 'Admin email'),
                        const SizedBox(height: AppSpacing.md),
                        const PasswordTextField(),
                        const SizedBox(height: AppSpacing.lg),
                        PrimaryButton(
                            label: 'Open admin dashboard',
                            onPressed: () => Navigator.pushReplacementNamed(
                                context, '/admin')),
                      ]),
                ),
              ),
            ),
          ),
        ),
      );
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<List<String>> _recentOrderRows(DemoStore store) => store.orders
      .take(5)
      .map((order) => [
            order.number,
            '${Formatters.taka(order.total)} | ${order.paymentStatus}',
            order.status
          ])
      .toList();

  List<List<String>> _recentVisitorRows(DemoStore store) => store.visitors
      .take(5)
      .map((visitor) => [
            visitor.name,
            '${visitor.destination} | In ${visitor.timeIn}',
            visitor.status
          ])
      .toList();

  List<List<String>> _recentQrRows(DemoStore store) => store.qrs
      .take(5)
      .map((qr) => [
            qr.title,
            '${qr.serial} | ${qr.scans} scans',
            qr.isActive ? 'Active' : 'Inactive'
          ])
      .toList();

  List<List<String>> _recentUserRows(DemoStore store) => store.users
      .take(5)
      .map((user) => [user.name, user.role.label, user.status])
      .toList();

  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    final pendingOrders = store.orders
        .where((o) => o.status == 'Pending' || o.status == 'Processing')
        .length;
    return AppScreen(title: 'Admin Dashboard', role: UserRole.admin, children: [
      Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [
        SizedBox(
            width: 260,
            child: SummaryCard(
                title: 'Total Users',
                value: '${store.users.length}',
                icon: Icons.people)),
        SizedBox(
            width: 260,
            child: SummaryCard(
                title: 'Total Orders',
                value: '${store.orders.length}',
                icon: Icons.receipt_long)),
        SizedBox(
            width: 260,
            child: SummaryCard(
                title: 'Active QR Codes',
                value: '${store.activeQrCount}',
                icon: Icons.qr_code_2)),
        SizedBox(
            width: 260,
            child: SummaryCard(
                title: 'Today Visitors',
                value: '${store.visitors.length}',
                icon: Icons.fact_check)),
        SizedBox(
            width: 260,
            child: SummaryCard(
                title: 'Pending Orders',
                value: '$pendingOrders',
                icon: Icons.pending_actions)),
        SizedBox(
            width: 260,
            child: SummaryCard(
                title: 'Monthly QR Scans',
                value: '${store.totalQrScans}',
                icon: Icons.insights)),
      ]),
      const SizedBox(height: AppSpacing.lg),
      SectionHeader(
          title: 'Recent orders',
          actionLabel: 'Reports',
          onAction: () => Navigator.pushNamed(context, '/admin/reports')),
      AdminTable(rows: _recentOrderRows(store)),
      const SectionHeader(title: 'Recent visitor logs'),
      AdminTable(rows: _recentVisitorRows(store)),
      const SectionHeader(title: 'Recent QR activity'),
      AdminTable(rows: _recentQrRows(store)),
      const SectionHeader(title: 'Recent user activity'),
      AdminTable(rows: _recentUserRows(store)),
      const SizedBox(height: AppSpacing.lg),
      const Card(
        child: ListTile(
          leading: Icon(Icons.verified_user),
          title: Text('Role-based permissions'),
          subtitle: Text(
              'Admin and super admin screens live inside this same Flutter app. Backend RBAC will enforce access at API level.'),
        ),
      ),
    ]);
  }
}

class AdminCrudScreen extends StatefulWidget {
  const AdminCrudScreen({super.key, required this.title});

  final String title;

  @override
  State<AdminCrudScreen> createState() => _AdminCrudScreenState();
}

class _AdminCrudScreenState extends State<AdminCrudScreen> {
  List<List<String>> get _rows {
    final store = DemoStore.instance;
    final title = widget.title;
    if (title.contains('User') || title.contains('Security Staff')) {
      return store.users
          .map((user) => [user.name, user.role.label, user.status])
          .toList();
    }
    if (title.contains('Product')) {
      return store.products
          .map((product) => [product.name, product.category, product.status])
          .toList();
    }
    if (title.contains('Order')) {
      return store.orders.isEmpty
          ? const [
              ['JJ-10024', 'Rahim Uddin | BDT 1,978', 'Processing']
            ]
          : store.orders
              .map((order) => [order.number, order.address, order.status])
              .toList();
    }
    if (title.contains('Visitor')) {
      return store.visitors
          .map((visitor) => [
                visitor.name,
                '${visitor.destination} | ${visitor.host}',
                visitor.status
              ])
          .toList();
    }
    if (title.contains('QR')) {
      return store.qrs
          .map((qr) =>
              [qr.title, qr.serial, qr.isActive ? 'Active' : 'Inactive'])
          .toList();
    }
    return MockData.adminRows;
  }

  List<Widget> _moduleCards(BuildContext context) {
    if (widget.title.contains('QR Code')) {
      return const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionHeader(title: 'QR code generator'),
              AppTextField(label: 'QR label'),
              SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Target type'),
              SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Target value'),
              SizedBox(height: AppSpacing.md),
              PrimaryButton(label: 'Preview / generate placeholder'),
            ]),
          ),
        ),
      ];
    }
    if (widget.title.contains('Activation')) {
      return const [
        Card(
            child: ListTile(
                leading: Icon(Icons.verified),
                title: Text('Serial verification queue'),
                subtitle: Text(
                    'Approve, reject, and assign QR serials to registered users.'))),
      ];
    }
    if (widget.title.contains('Coupon')) {
      return const [
        Card(
            child: ListTile(
                leading: Icon(Icons.local_offer),
                title: Text('Coupon form placeholder'),
                subtitle: Text(
                    'Code, discount type, value, minimum order, usage limit, and validity date fields.'))),
      ];
    }
    if (widget.title.contains('Banner')) {
      return const [
        Card(
            child: ListTile(
                leading: Icon(Icons.image),
                title: Text('Banner upload placeholder'),
                subtitle: Text(
                    'Image, link type, display order, and publication status fields.'))),
      ];
    }
    if (widget.title.contains('Notification')) {
      return const [
        Card(
            child: ListTile(
                leading: Icon(Icons.campaign),
                title: Text('Broadcast notification placeholder'),
                subtitle: Text(
                    'Audience, title, message, and push notification channel.'))),
      ];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) =>
      AppScreen(title: widget.title, role: UserRole.admin, children: [
        Row(children: [
          Expanded(
              child: Text(widget.title,
                  style: Theme.of(context).textTheme.titleLarge)),
          FilledButton.icon(
              onPressed: () {
                DemoStore.instance.adminCreateFor(widget.title);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(DemoStore.instance.lastMessage ??
                        'Admin action completed')));
              },
              icon: const Icon(Icons.add),
              label: const Text('Create')),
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
        ..._moduleCards(context),
        const Card(
            child: ListTile(
                leading: Icon(Icons.tune),
                title: Text('Responsive add/edit form placeholder'),
                subtitle: Text(
                    'Two-column on desktop, one-column on mobile during real form implementation.'))),
        AdminTable(rows: _rows),
      ]);
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  Map<String, int> _countBy<T>(
      Iterable<T> items, String Function(T item) keyOf) {
    final counts = <String, int>{};
    for (final item in items) {
      final key = keyOf(item);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  List<List<String>> _countRows(Map<String, int> counts, String label) =>
      counts.entries
          .map((entry) => [entry.key, label, '${entry.value}'])
          .toList();

  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    final revenue = store.orders.fold(0, (total, order) => total + order.total);
    final orderStatusCounts = _countBy(store.orders, (order) => order.status);
    final paymentStatusCounts =
        _countBy(store.orders, (order) => order.paymentStatus);
    final visitorStatusCounts =
        _countBy(store.visitors, (visitor) => visitor.status);
    final userRoleCounts = _countBy(store.users, (user) => user.role.label);
    final userStatusCounts = _countBy(store.users, (user) => user.status);
    final qrRows = store.qrs
        .map((qr) => [
              qr.title,
              '${qr.serial} | ${qr.scans} scans',
              qr.isActive ? 'Active' : 'Inactive'
            ])
        .toList();

    return AppScreen(title: 'Reports', role: UserRole.admin, children: [
      const Card(
          child: ListTile(
              leading: Icon(Icons.date_range),
              title: Text('Date range filter'),
              subtitle: Text('This month | Export CSV/PDF placeholder'))),
      SummaryCard(
          title: 'QR scans this month',
          value: '${store.totalQrScans}',
          icon: Icons.bar_chart),
      SummaryCard(
          title: 'Orders this month',
          value: '${store.orders.length}',
          icon: Icons.shopping_bag),
      SummaryCard(
          title: 'Visitors this month',
          value: '${store.visitors.length}',
          icon: Icons.fact_check),
      SummaryCard(
          title: 'Revenue this month',
          value: Formatters.taka(revenue),
          icon: Icons.payments),
      const SectionHeader(title: 'Order report'),
      AdminTable(rows: _countRows(orderStatusCounts, 'Order status')),
      const SectionHeader(title: 'Payment report'),
      AdminTable(rows: _countRows(paymentStatusCounts, 'Payment status')),
      const SectionHeader(title: 'QR scan report'),
      AdminTable(rows: qrRows),
      const SectionHeader(title: 'Visitor report'),
      AdminTable(rows: _countRows(visitorStatusCounts, 'Visitor status')),
      const SectionHeader(title: 'User role report'),
      AdminTable(rows: _countRows(userRoleCounts, 'User role')),
      const SectionHeader(title: 'User status report'),
      AdminTable(rows: _countRows(userStatusCounts, 'User status')),
      AspectRatio(
          aspectRatio: 2.6,
          child: Card(
              child: Center(
                  child: Text(
                      'Revenue ${Formatters.taka(revenue)} | QR scans ${store.totalQrScans} | Visitors ${store.visitors.length}')))),
    ]);
  }
}

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppScreen(title: 'Settings', role: UserRole.superAdmin, children: [
        AppTextField(label: 'Company name'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Support phone'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Payment gateway mode'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Save settings'),
      ]);
}
