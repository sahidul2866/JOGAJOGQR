import 'package:flutter/material.dart';

import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'User Dashboard', role: UserRole.registeredUser, selectedIndex: 0, children: [
        const SummaryCard(title: 'Total QR scans', value: '128', icon: Icons.insights),
        const SummaryCard(title: 'Active QR products', value: '1', icon: Icons.qr_code_2),
        const SummaryCard(title: 'Open orders', value: '1', icon: Icons.receipt_long),
        SectionHeader(title: 'My QR codes', actionLabel: 'Manage', onAction: () => Navigator.pushNamed(context, '/my-qr-codes')),
        ...MockData.qrs.map((qr) => QRInfoCard(qr: qr)),
      ]);
}
