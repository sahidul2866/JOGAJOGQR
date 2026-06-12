import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class QRScannerScreen extends StatelessWidget {
  const QRScannerScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const AppScreen(title: 'QR Scanner', children: [
        InfoPanel(
            icon: Icons.camera_alt,
            title: 'Ready to scan',
            message:
                'Point your camera at any Jogajog QR. Native camera integration will replace this placeholder.'),
        AspectRatio(
          aspectRatio: 1,
          child: Card(
            child: Center(
              child: SizedBox(
                width: 220,
                height: 220,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      border: Border.fromBorderSide(
                          BorderSide(color: AppColors.primary, width: 3)),
                      borderRadius: BorderRadius.all(Radius.circular(18))),
                  child: Center(child: Icon(Icons.qr_code_scanner, size: 96)),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text('Camera scanner placeholder.'),
      ]);
}

class MyQRCodesScreen extends StatefulWidget {
  const MyQRCodesScreen({super.key});

  @override
  State<MyQRCodesScreen> createState() => _MyQRCodesScreenState();
}

class _MyQRCodesScreenState extends State<MyQRCodesScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(
        title: 'My QR Codes',
        selectedIndex: 2,
        role: UserRole.registeredUser,
        children: [
          const InfoPanel(
              icon: Icons.qr_code_2,
              title: 'Your active QR products',
              message:
                  'Manage vehicle, home, and lost-and-found QR profiles from one place.'),
          ...store.qrs.map((qr) => QRInfoCard(
              qr: qr,
              onTap: () => Navigator.pushNamed(context, '/qr-profile-edit'))),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
              label: 'Activate new QR',
              onPressed: () => Navigator.pushNamed(context, '/qr-activation')),
          SecondaryButton(
              label: 'View analytics',
              onPressed: () => Navigator.pushNamed(context, '/qr-analytics')),
        ]);
  }
}

class QRAnalyticsScreen extends StatefulWidget {
  const QRAnalyticsScreen({super.key});

  @override
  State<QRAnalyticsScreen> createState() => _QRAnalyticsScreenState();
}

class _QRAnalyticsScreenState extends State<QRAnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(
        title: 'QR Analytics',
        role: UserRole.registeredUser,
        children: [
          SummaryCard(
              title: 'Today scans',
              value:
                  '${store.qrs.where((qr) => qr.lastScan == 'Just now').length}',
              icon: Icons.today),
          SummaryCard(
              title: 'Total scans',
              value: '${store.totalQrScans}',
              icon: Icons.calendar_month),
          SummaryCard(
              title: 'Last scan',
              value: store.qrs.isEmpty ? 'None' : store.qrs.first.lastScan,
              icon: Icons.access_time),
          const AspectRatio(
            aspectRatio: 1.8,
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Scan trend',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      SizedBox(height: AppSpacing.md),
                      Expanded(
                          child: Center(
                              child: Icon(Icons.bar_chart,
                                  size: 72, color: AppColors.primary))),
                    ]),
              ),
            ),
          ),
          const SectionHeader(title: 'Recent scan activity'),
          ...store.qrs.map((qr) => QRInfoCard(
                qr: qr,
                onTap: () {
                  store.recordQrScan(qr);
                  setState(() {});
                },
              )),
        ]);
  }
}

class QRActivationScreen extends StatefulWidget {
  const QRActivationScreen({super.key});

  @override
  State<QRActivationScreen> createState() => _QRActivationScreenState();
}

class _QRActivationScreenState extends State<QRActivationScreen> {
  final serialController = TextEditingController(text: 'JQ-NEW-00001');
  final titleController = TextEditingController(text: 'New Jogajog QR');
  final phoneController = TextEditingController(text: '01700000002');

  @override
  void dispose() {
    serialController.dispose();
    titleController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AppScreen(title: 'Activate QR', role: UserRole.registeredUser, children: [
        const InfoPanel(
            icon: Icons.verified,
            title: 'Activate safely',
            message:
                'Enter the serial number printed on your Jogajog product. Activation links this QR to your account.'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionHeader(title: 'QR serial details'),
              AppTextField(
                  label: 'QR serial number', controller: serialController),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                  label: 'Product nickname', controller: titleController),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                  label: 'Primary phone number', controller: phoneController),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                  label: 'Verify and activate',
                  onPressed: () {
                    DemoStore.instance.activateQr(serialController.text.trim(),
                        titleController.text.trim());
                    setState(() {});
                  }),
            ]),
          ),
        ),
        const InfoPanel(
            icon: Icons.tips_and_updates_outlined,
            title: 'Before you submit',
            message:
                'Check that the serial number matches the printed label. One serial can be activated by one account only.'),
        InfoPanel(
            icon: Icons.check_circle_outline,
            title: 'Activation status',
            message: DemoStore.instance.lastMessage ??
                'When verified, the QR will move to My QR Codes.',
            accentColor: AppColors.success),
      ]);
}

class QRProfileEditScreen extends StatefulWidget {
  const QRProfileEditScreen({super.key});

  @override
  State<QRProfileEditScreen> createState() => _QRProfileEditScreenState();
}

class _QRProfileEditScreenState extends State<QRProfileEditScreen> {
  late final titleController = TextEditingController(
      text: DemoStore.instance.qrs.isEmpty
          ? ''
          : DemoStore.instance.qrs.first.title);
  late final typeController = TextEditingController(
      text: DemoStore.instance.qrs.isEmpty
          ? ''
          : DemoStore.instance.qrs.first.type);

  @override
  void dispose() {
    titleController.dispose();
    typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScreen(
          title: 'QR Profile Edit',
          role: UserRole.registeredUser,
          selectedIndex: 2,
          children: [
            const InfoPanel(
                icon: Icons.edit_note,
                title: 'Update QR information',
                message:
                    'These details help visitors or finders contact you quickly after scanning your QR.'),
            const SectionHeader(title: 'Public QR profile'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(children: [
                  AppTextField(
                      label: 'Display title', controller: titleController),
                  const SizedBox(height: AppSpacing.md),
                  const AppTextField(label: 'Contact phone'),
                  const SizedBox(height: AppSpacing.md),
                  const AppTextField(label: 'Emergency contact'),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                      label: 'Visible message',
                      maxLines: 3,
                      controller: typeController),
                ]),
              ),
            ),
            const SectionHeader(title: 'Linked product details'),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(children: [
                  AppTextField(label: 'Vehicle registration or item ID'),
                  SizedBox(height: AppSpacing.md),
                  AppTextField(label: 'Address or location note'),
                  SizedBox(height: AppSpacing.md),
                  AppTextField(label: 'Private note', maxLines: 3),
                ]),
              ),
            ),
            const InfoPanel(
                icon: Icons.visibility_outlined,
                title: 'Privacy reminder',
                message:
                    'Only share contact details that you are comfortable showing after a QR scan.'),
            PrimaryButton(
                label: 'Save QR profile',
                onPressed: () {
                  final store = DemoStore.instance;
                  if (store.qrs.isNotEmpty) {
                    store.updateQrProfile(store.qrs.first, titleController.text,
                        typeController.text);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                            Text(store.lastMessage ?? 'QR profile saved')));
                  }
                }),
            SecondaryButton(
                label: 'Back to My QR Codes',
                onPressed: () => Navigator.pushNamed(context, '/my-qr-codes')),
          ]);
}
