import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class VisitorEntryFormScreen extends StatefulWidget {
  const VisitorEntryFormScreen({super.key});

  @override
  State<VisitorEntryFormScreen> createState() => _VisitorEntryFormScreenState();
}

class _VisitorEntryFormScreenState extends State<VisitorEntryFormScreen> {
  final nameController = TextEditingController(text: 'New Visitor');
  final phoneController = TextEditingController(text: '01800000009');
  final vehicleController =
      TextEditingController(text: 'Dhaka Metro GA-99-1001');
  final destinationController = TextEditingController(text: 'Flat A-5');
  final hostController = TextEditingController(text: 'Mr. Karim');

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    vehicleController.dispose();
    destinationController.dispose();
    hostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScreen(
          title: 'Visitor Entry',
          role: UserRole.securityStaff,
          children: [
            const InfoPanel(
                icon: Icons.fact_check,
                title: 'New visitor record',
                message:
                    'Capture the required information before allowing access. Entry time will be saved automatically.'),
            const _SecurityShiftCard(),
            _FormSection(
              title: 'Visitor information',
              icon: Icons.person_outline,
              children: [
                AppTextField(label: 'Visitor name', controller: nameController),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                    label: 'Phone number', controller: phoneController),
                const SizedBox(height: AppSpacing.md),
                const AppTextField(label: 'NID or ID reference'),
                const SizedBox(height: AppSpacing.md),
                const AppTextField(label: 'Address', maxLines: 2),
              ],
            ),
            const _FormSection(
              title: 'Vehicle information',
              icon: Icons.directions_car_outlined,
              children: [
                AppTextField(label: 'Vehicle type'),
                SizedBox(height: AppSpacing.md),
              ],
            ),
            AppTextField(
                label: 'Vehicle registration number',
                controller: vehicleController),
            _FormSection(
              title: 'Destination information',
              icon: Icons.apartment,
              children: [
                AppTextField(
                    label: 'Flat, office, or floor',
                    controller: destinationController),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                    label: 'Visiting person', controller: hostController),
                const SizedBox(height: AppSpacing.md),
                const AppTextField(label: 'Purpose of visit'),
              ],
            ),
            const _FormSection(
              title: 'Photo and notes',
              icon: Icons.photo_camera_outlined,
              children: [
                _CaptureTile(
                    icon: Icons.person_pin,
                    title: 'Visitor photo',
                    subtitle: 'Capture face photo for the log'),
                SizedBox(height: AppSpacing.sm),
                _CaptureTile(
                    icon: Icons.directions_car,
                    title: 'Vehicle photo',
                    subtitle: 'Optional vehicle or number plate image'),
                SizedBox(height: AppSpacing.md),
                AppTextField(label: 'Security notes', maxLines: 3),
              ],
            ),
            PrimaryButton(
                label: 'Submit visitor entry',
                onPressed: () {
                  DemoStore.instance.addVisitor(VisitorLog(
                      nameController.text.trim(),
                      phoneController.text.trim(),
                      destinationController.text.trim(),
                      'Checked-in',
                      'Now',
                      'Pending',
                      vehicleController.text.trim(),
                      hostController.text.trim()));
                  Navigator.pushReplacementNamed(context, '/visitor-list');
                }),
          ]);
}

class VisitorPhotoCaptureScreen extends StatelessWidget {
  const VisitorPhotoCaptureScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppScreen(
          title: 'Capture Photo',
          role: UserRole.securityStaff,
          children: [
            InfoPanel(
                icon: Icons.photo_camera,
                title: 'Photo capture',
                message:
                    'Keep the visitor centered and make sure the photo is clear before saving.'),
            AspectRatio(
              aspectRatio: 1,
              child: Card(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.add_a_photo, size: 88, color: AppColors.primary),
                    SizedBox(height: AppSpacing.md),
                    Text('Camera preview placeholder',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                        'Native camera capture will be connected during integration.'),
                  ]),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            PrimaryButton(label: 'Use this photo'),
            SecondaryButton(label: 'Retake photo'),
          ]);
}

class VisitorListScreen extends StatefulWidget {
  const VisitorListScreen({super.key});

  @override
  State<VisitorListScreen> createState() => _VisitorListScreenState();
}

class _VisitorListScreenState extends State<VisitorListScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(
        title: 'Visitor Logs',
        role: UserRole.securityStaff,
        children: [
          const AppHeroCard(
            title: 'Security desk',
            subtitle:
                'Record entries, monitor active visitors, and complete checkout from one practical screen.',
            icon: Icons.security,
          ),
          const SizedBox(height: AppSpacing.md),
          SummaryCard(
              title: 'Inside now',
              value:
                  '${store.visitors.where((v) => v.status == 'Checked-in').length}',
              icon: Icons.meeting_room),
          SummaryCard(
              title: 'Checked out today',
              value:
                  '${store.visitors.where((v) => v.status == 'Checked-out').length}',
              icon: Icons.logout),
          SummaryCard(
              title: 'Pending review',
              value:
                  '${store.visitors.where((v) => v.status == 'Pending').length}',
              icon: Icons.pending),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            QuickActionCard(
                icon: Icons.person_add_alt_1,
                title: 'New entry',
                subtitle: 'Create a visitor record quickly.',
                onTap: () => Navigator.pushNamed(context, '/visitor-entry')),
            QuickActionCard(
                icon: Icons.warning_amber,
                title: 'Emergency',
                subtitle: 'Raise an urgent security alert.',
                onTap: () => Navigator.pushNamed(context, '/emergency-alert')),
          ]),
          const SectionHeader(title: 'Today visitors'),
          const Wrap(spacing: AppSpacing.sm, children: [
            FilterChip(label: Text('Today'), selected: true, onSelected: null),
            FilterChip(label: Text('Checked-in'), onSelected: null),
            FilterChip(label: Text('Checked-out'), onSelected: null),
            FilterChip(label: Text('Pending'), onSelected: null),
          ]),
          const SizedBox(height: AppSpacing.md),
          ...store.visitors.map((visitor) => VisitorInfoCard(
                visitor: visitor,
                onTap: () => Navigator.pushNamed(context, '/visitor-details'),
              )),
        ]);
  }
}

class VisitorDetailsScreen extends StatelessWidget {
  const VisitorDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visitor = DemoStore.instance.visitors.first;
    return AppScreen(
        title: 'Visitor Details',
        role: UserRole.securityStaff,
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(children: [
                CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.softGreenBackground,
                    child:
                        Icon(Icons.person, size: 44, color: AppColors.primary)),
                SizedBox(height: AppSpacing.sm),
                Text('Rahim Uddin',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                SizedBox(height: AppSpacing.xs),
                StatusBadge(label: 'Checked-in', icon: Icons.verified),
              ]),
            ),
          ),
          const SectionHeader(title: 'Entry summary'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(children: [
                _DetailRow(
                    icon: Icons.phone, label: 'Phone', value: '+8801710000000'),
                _DetailRow(
                    icon: Icons.apartment,
                    label: 'Destination',
                    value: 'Flat A-5'),
                _DetailRow(
                    icon: Icons.person_search,
                    label: 'Visiting',
                    value: 'Mr. Karim'),
                _DetailRow(
                    icon: Icons.directions_car,
                    label: 'Vehicle',
                    value: 'Dhaka Metro GA-11-4587'),
              ]),
            ),
          ),
          const SectionHeader(title: 'Timing'),
          VisitorInfoCard(visitor: visitor),
          const InfoPanel(
              icon: Icons.notes_outlined,
              title: 'Security note',
              message:
                  'Visitor came for a scheduled family visit. ID checked at gate.'),
          PrimaryButton(
              label: 'Checkout visitor',
              onPressed: () =>
                  Navigator.pushNamed(context, '/visitor-checkout')),
        ]);
  }
}

class VisitorCheckoutScreen extends StatelessWidget {
  const VisitorCheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visitor = DemoStore.instance.visitors.first;
    return AppScreen(
        title: 'Visitor Checkout',
        role: UserRole.securityStaff,
        children: [
          const InfoPanel(
              icon: Icons.logout,
              title: 'Confirm checkout',
              message:
                  'Confirm only after the visitor leaves the building. Exit time will be saved automatically.'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(children: [
                _DetailRow(
                    icon: Icons.person, label: 'Visitor', value: visitor.name),
                _DetailRow(
                    icon: Icons.apartment,
                    label: 'Destination',
                    value: visitor.destination),
                _DetailRow(
                    icon: Icons.login, label: 'Time in', value: visitor.timeIn),
                const _DetailRow(
                    icon: Icons.logout, label: 'Time out', value: 'Now'),
              ]),
            ),
          ),
          const InfoPanel(
              icon: Icons.check_circle_outline,
              title: 'Ready to close record',
              message: 'The visitor status will change to Checked-out.',
              accentColor: AppColors.success),
          PrimaryButton(
              label: 'Confirm checkout',
              onPressed: () {
                DemoStore.instance.checkoutVisitor(visitor);
                Navigator.pushReplacementNamed(context, '/visitor-list');
              }),
          SecondaryButton(
              label: 'Cancel',
              onPressed: () =>
                  Navigator.pushNamed(context, '/visitor-details')),
        ]);
  }
}

class EmergencyAlertScreen extends StatefulWidget {
  const EmergencyAlertScreen({super.key});

  @override
  State<EmergencyAlertScreen> createState() => _EmergencyAlertScreenState();
}

class _EmergencyAlertScreenState extends State<EmergencyAlertScreen> {
  final alertController = TextEditingController();

  @override
  void dispose() {
    alertController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScreen(
          title: 'Emergency Alert',
          role: UserRole.securityStaff,
          children: [
            const InfoPanel(
                icon: Icons.warning_amber,
                title: 'Use only for urgent situations',
                message:
                    'This creates an alert record for admin review and security follow-up.',
                accentColor: AppColors.danger),
            const _EmergencyChoice(
                icon: Icons.person_off_outlined,
                title: 'Suspicious visitor',
                subtitle: 'Unknown or refusing to provide details'),
            const _EmergencyChoice(
                icon: Icons.car_crash_outlined,
                title: 'Vehicle concern',
                subtitle: 'Blocked gate, unsafe parking, or unknown vehicle'),
            const _EmergencyChoice(
                icon: Icons.local_fire_department_outlined,
                title: 'Immediate danger',
                subtitle: 'Use only for serious building safety issues'),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
                label: 'Alert details',
                maxLines: 4,
                controller: alertController),
            const SizedBox(height: AppSpacing.md),
            const AppTextField(label: 'Location or gate'),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
                label: 'Send emergency alert',
                onPressed: () {
                  DemoStore.instance.addEmergencyAlert(alertController.text);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(DemoStore.instance.lastMessage ??
                          'Emergency alert recorded')));
                }),
          ]);
}

class _SecurityShiftCard extends StatelessWidget {
  const _SecurityShiftCard();

  @override
  Widget build(BuildContext context) => const Card(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            CircleAvatar(
                backgroundColor: AppColors.softGreenBackground,
                child: Icon(Icons.badge_outlined, color: AppColors.primary)),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guard Amin',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    SizedBox(height: AppSpacing.xs),
                    Text('Gate 1 | Morning shift | Today'),
                  ]),
            ),
            StatusBadge(label: 'On duty'),
          ]),
        ),
      );
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(
                  backgroundColor: AppColors.softGreenBackground,
                  child: Icon(icon, color: AppColors.primary)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                  child: Text(title,
                      style: Theme.of(context).textTheme.titleMedium)),
            ]),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ]),
        ),
      );
}

class _CaptureTile extends StatelessWidget {
  const _CaptureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        color: AppColors.softGreenBackground,
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w800))),
        ]),
      );
}

class _EmergencyChoice extends StatelessWidget {
  const _EmergencyChoice({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.softRedBackground,
        child: ListTile(
          leading: CircleAvatar(
              backgroundColor: AppColors.danger.withValues(alpha: .12),
              child: Icon(icon, color: AppColors.danger)),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.radio_button_unchecked),
        ),
      );
}
