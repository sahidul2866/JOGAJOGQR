import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.softGreenBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(children: [
                  const JogajogBrandMark(size: 86),
                  const SizedBox(height: AppSpacing.md),
                  Text('Jogajog',
                      style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.softGreenBackground,
                              child: Icon(icon, color: AppColors.primary),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: AppSpacing.sm),
                            Text(subtitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: AppSpacing.lg),
                            ...children,
                          ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

class JogajogBrandMark extends StatelessWidget {
  const JogajogBrandMark({super.key, this.size = 132});
  final double size;

  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.center, children: [
        Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle)),
        Positioned(
          right: size * .14,
          top: size * .14,
          child: Container(
              width: size * .3,
              height: size * .3,
              decoration: const BoxDecoration(
                  color: AppColors.accent, shape: BoxShape.circle)),
        ),
        Icon(Icons.qr_code_2, size: size * .44, color: Colors.white),
      ]);
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.softGreenBackground,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const JogajogBrandMark(),
                const SizedBox(height: AppSpacing.lg),
                Text('Jogajog',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: AppSpacing.md),
                const Text(
                    'Single app for public users, registered users, security staff, admins, and super admins.'),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                    label: 'Get started',
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/onboarding')),
                SecondaryButton(
                    label: 'Login / choose role',
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/login')),
              ]),
            ),
          ),
        ),
      );
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: 'Welcome', children: [
        AppHeroCard(
          title: 'Welcome to Jogajog',
          subtitle:
              'A clean, secure service platform for QR products, support, shopping, and visitor management.',
          icon: Icons.flag,
          actionLabel: 'Explore home',
          onAction: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
        const SectionHeader(title: 'What you can do'),
        const FeatureTile(
            icon: Icons.storefront,
            title: 'Shop and checkout',
            message:
                'Browse QR products, coupons, delivery, and order status.'),
        const FeatureTile(
            icon: Icons.qr_code_2,
            title: 'Activate and track QR',
            message: 'Activate product serials and view QR scan analytics.'),
        const FeatureTile(
            icon: Icons.security,
            title: 'Visitor security',
            message:
                'Record visitor entries and emergency alerts for buildings.'),
        const FeatureTile(
            icon: Icons.support_agent,
            title: 'Support channels',
            message: 'Call, WhatsApp, email, and social follow shortcuts.'),
        PrimaryButton(
            label: 'Continue public',
            onPressed: () => Navigator.pushReplacementNamed(context, '/home')),
        SecondaryButton(
            label: 'Choose role login',
            onPressed: () => Navigator.pushReplacementNamed(context, '/login')),
      ]);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController(text: 'rahim@jogajog.local');
  final passwordController = TextEditingController(text: 'secret123');

  Future<void> _login(UserRole role, String route) async {
    final ok = await DemoStore.instance.login(
      usernameController.text.trim(),
      passwordController.text,
      requiredRole: role,
    );
    setState(() {});
    if (ok && mounted) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
          title: 'Welcome back',
          subtitle:
              'Login with your phone or email to manage QR products, orders, and visitor records.',
          icon: Icons.lock_open,
          children: [
            AppTextField(
                label: 'Phone or email', controller: usernameController),
            const SizedBox(height: AppSpacing.md),
            PasswordTextField(controller: passwordController),
            const SizedBox(height: AppSpacing.md),
            InfoPanel(
                icon:
                    DemoStore.instance.lastMessage?.contains('Invalid') == true
                        ? Icons.error_outline
                        : Icons.check_circle,
                title: 'Login status',
                message: DemoStore.instance.lastMessage ??
                    'Use seeded credentials or register a new account.',
                accentColor:
                    DemoStore.instance.lastMessage?.contains('Invalid') == true
                        ? AppColors.danger
                        : AppColors.success),
            const SizedBox(height: AppSpacing.md),
            const Card(
              child: ListTile(
                leading: Icon(Icons.storage),
                title: Text('Seeded local backend users'),
                subtitle: Text(
                    'Admin: admin@jogajog.local / secret123\nUser: rahim@jogajog.local / secret123\nSecurity: guard@jogajog.local / secret123'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
                label: 'Login as registered user',
                onPressed: () => _login(UserRole.registeredUser, '/dashboard')),
            SecondaryButton(
                label: 'Security staff login',
                onPressed: () {
                  usernameController.text = 'guard@jogajog.local';
                  _login(UserRole.securityStaff, '/visitor-list');
                }),
            SecondaryButton(
                label: 'Login as admin',
                onPressed: () {
                  usernameController.text = 'admin@jogajog.local';
                  _login(UserRole.admin, '/admin');
                }),
            const SizedBox(height: AppSpacing.md),
            const Row(children: [
              Expanded(child: Divider()),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or')),
              Expanded(child: Divider())
            ]),
            const SizedBox(height: AppSpacing.md),
            const SecondaryButton(label: 'Continue with Google'),
            const SecondaryButton(label: 'Continue with Apple'),
            const SecondaryButton(label: 'Continue with Facebook'),
            TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, '/forgot-password'),
                child: const Text('Forgot password?')),
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/register'),
                child: const Text('Create account')),
          ]);
}

class SecurityLoginScreen extends StatefulWidget {
  const SecurityLoginScreen({super.key});

  @override
  State<SecurityLoginScreen> createState() => _SecurityLoginScreenState();
}

class _SecurityLoginScreenState extends State<SecurityLoginScreen> {
  final usernameController = TextEditingController(text: 'guard@jogajog.local');
  final passwordController = TextEditingController(text: 'secret123');

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
          title: 'Security desk login',
          subtitle:
              'Sign in to record visitors, manage checkout, and raise emergency alerts for your assigned building.',
          icon: Icons.security,
          children: [
            const InfoPanel(
                icon: Icons.apartment,
                title: 'Assigned location',
                message: 'Green Tower, Dhaka | Gate 1 security desk'),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
                label: 'Staff ID, phone, or email',
                controller: usernameController),
            const SizedBox(height: AppSpacing.md),
            PasswordTextField(controller: passwordController),
            const SizedBox(height: AppSpacing.md),
            InfoPanel(
                icon: Icons.verified_user_outlined,
                title: 'Security access',
                message: DemoStore.instance.lastMessage ??
                    'Only approved security staff can open visitor records and emergency alert tools.'),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
                label: 'Open security desk',
                onPressed: () async {
                  final ok = await DemoStore.instance.login(
                      usernameController.text.trim(), passwordController.text,
                      requiredRole: UserRole.securityStaff);
                  if (!context.mounted) return;
                  setState(() {});
                  if (ok) {
                    Navigator.pushReplacementNamed(context, '/visitor-list');
                  }
                }),
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Use another account')),
          ]);
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
          title: 'Create your account',
          subtitle:
              'Register once to activate QR products, track orders, and receive important alerts.',
          icon: Icons.person_add_alt_1,
          children: [
            AppTextField(label: 'Full name', controller: nameController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Phone number', controller: phoneController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Email', controller: emailController),
            const SizedBox(height: AppSpacing.md),
            PasswordTextField(controller: passwordController),
            const SizedBox(height: AppSpacing.md),
            PasswordTextField(
                label: 'Confirm password', controller: confirmController),
            const SizedBox(height: AppSpacing.md),
            InfoPanel(
                icon: Icons.info_outline,
                title: 'Registration status',
                message: DemoStore.instance.lastMessage ??
                    'New accounts are created as normal registered users.'),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
                label: 'Create account',
                onPressed: () async {
                  if (passwordController.text != confirmController.text) {
                    DemoStore.instance.lastMessage = 'Passwords do not match.';
                    setState(() {});
                    return;
                  }
                  final ok = await DemoStore.instance.register(
                      name: nameController.text.trim().isEmpty
                          ? 'New Jogajog User'
                          : nameController.text.trim(),
                      email: emailController.text.trim(),
                      phone: phoneController.text.trim(),
                      password: passwordController.text);
                  if (!context.mounted) return;
                  setState(() {});
                  if (ok) {
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  }
                }),
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Already have an account? Login')),
          ]);
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) => AuthScaffold(
          title: 'Forgot password?',
          subtitle:
              'Enter your phone or email. We will send a one-time verification code.',
          icon: Icons.password,
          children: [
            const AppTextField(label: 'Phone or email'),
            const SizedBox(height: AppSpacing.md),
            const InfoPanel(
                icon: Icons.sms,
                title: 'OTP delivery',
                message:
                    'A 6-digit code will be sent to your verified contact.'),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
                label: 'Send OTP',
                onPressed: () =>
                    Navigator.pushNamed(context, '/otp-verification')),
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Back to login')),
          ]);
}

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthScaffold(
          title: 'Verify OTP',
          subtitle: 'Enter the 6-digit code sent to your phone or email.',
          icon: Icons.verified,
          children: [
            Row(
                children: List.generate(
                    6,
                    (index) => const Expanded(
                        child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 3),
                            child: AppTextField(label: ''))))),
            const SizedBox(height: AppSpacing.md),
            const InfoPanel(
                icon: Icons.timer,
                title: 'Code expires in 05:00',
                message:
                    'If you do not receive the code, request a new OTP after the timer ends.'),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
                label: 'Verify code',
                onPressed: () =>
                    Navigator.pushNamed(context, '/reset-password')),
            const SecondaryButton(label: 'Resend OTP'),
            TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, '/forgot-password'),
                child: const Text('Change phone or email')),
          ]);
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final usernameController = TextEditingController(text: 'rahim@jogajog.local');
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
          title: 'Reset password',
          subtitle: 'Create a new secure password for your Jogajog account.',
          icon: Icons.lock_reset,
          children: [
            AppTextField(
                label: 'Phone or email', controller: usernameController),
            const SizedBox(height: AppSpacing.md),
            PasswordTextField(
                label: 'New password', controller: passwordController),
            const SizedBox(height: AppSpacing.md),
            PasswordTextField(
                label: 'Confirm new password', controller: confirmController),
            const SizedBox(height: AppSpacing.md),
            InfoPanel(
                icon: Icons.check_circle,
                title: 'Password reset status',
                message: DemoStore.instance.lastMessage ??
                    'Use at least 8 characters with a mix of letters and numbers.',
                accentColor: AppColors.success),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
                label: 'Save new password',
                onPressed: () async {
                  if (passwordController.text != confirmController.text) {
                    DemoStore.instance.lastMessage = 'Passwords do not match.';
                    setState(() {});
                    return;
                  }
                  final ok = await DemoStore.instance.resetPassword(
                      usernameController.text.trim(), passwordController.text);
                  if (!context.mounted) return;
                  setState(() {});
                  if (ok) Navigator.pushNamed(context, '/login');
                }),
          ]);
}
