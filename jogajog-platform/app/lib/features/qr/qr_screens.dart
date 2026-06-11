import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class QRScannerScreen extends StatelessWidget {
  const QRScannerScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'QR Scanner', children: [
        AspectRatio(aspectRatio: 1, child: Card(child: Center(child: Icon(Icons.qr_code_scanner, size: 96)))),
        SizedBox(height: AppSpacing.md),
        Text('Camera scanner placeholder.'),
      ]);
}

class MyQRCodesScreen extends StatelessWidget {
  const MyQRCodesScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'My QR Codes', selectedIndex: 2, role: UserRole.registeredUser, children: [
        ...MockData.qrs.map((qr) => QRInfoCard(qr: qr)),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: 'Activate new QR', onPressed: () => Navigator.pushNamed(context, '/qr-activation')),
        SecondaryButton(label: 'View analytics', onPressed: () => Navigator.pushNamed(context, '/qr-analytics')),
      ]);
}

class QRAnalyticsScreen extends StatelessWidget {
  const QRAnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'QR Analytics', role: UserRole.registeredUser, children: [
        SummaryCard(title: 'Today scans', value: '12', icon: Icons.today),
        SummaryCard(title: 'This month', value: '89', icon: Icons.calendar_month),
        SummaryCard(title: 'Last scan', value: '10:42 AM', icon: Icons.access_time),
      ]);
}

class QRActivationScreen extends StatelessWidget {
  const QRActivationScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Activate QR', role: UserRole.registeredUser, children: [
        Text('Enter the QR serial number printed on your product.'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'QR serial'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Verify serial'),
        Card(child: ListTile(leading: Icon(Icons.info_outline), title: Text('Verification result placeholder'))),
      ]);
}
