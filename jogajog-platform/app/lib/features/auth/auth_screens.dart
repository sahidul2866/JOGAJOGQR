import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.qr_code_2, size: 76),
                Text('Jogajog', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.md),
                const Text('Single app for public users, registered users, security staff, admins, and super admins.'),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(label: 'Get started', onPressed: () => Navigator.pushReplacementNamed(context, '/onboarding')),
                SecondaryButton(label: 'Login / choose role', onPressed: () => Navigator.pushReplacementNamed(context, '/login')),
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.verified_user_outlined, size: 48),
              const SizedBox(height: AppSpacing.md),
              Text('One app, role-based access', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              const Text('Public shopping, user QR dashboard, security visitor logs, and admin management are designed in one Flutter application.'),
            ]),
          ),
        ),
        const Card(child: ListTile(leading: Icon(Icons.storefront), title: Text('Shop and checkout'), subtitle: Text('Browse QR products, coupons, cart, delivery, and order status placeholders.'))),
        const Card(child: ListTile(leading: Icon(Icons.qr_code_2), title: Text('Activate and track QR'), subtitle: Text('Activation, analytics, scan alerts, and profile forms are ready for API wiring.'))),
        const Card(child: ListTile(leading: Icon(Icons.security), title: Text('Security and admin roles'), subtitle: Text('Visitor records and admin tables use mock data with role-aware navigation.'))),
        PrimaryButton(label: 'Continue public', onPressed: () => Navigator.pushReplacementNamed(context, '/home')),
        SecondaryButton(label: 'Choose role login', onPressed: () => Navigator.pushReplacementNamed(context, '/login')),
      ]);
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: 'Login', children: [
        const AppTextField(label: 'Phone or email'),
        const SizedBox(height: AppSpacing.md),
        const AppTextField(label: 'Password', obscureText: true),
        const SizedBox(height: AppSpacing.lg),
        Text('Mock role login for UI design. Backend JWT and permissions will replace this later.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: 'Login as registered user', onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard')),
        SecondaryButton(label: 'Login as security staff', onPressed: () => Navigator.pushReplacementNamed(context, '/visitor-list')),
        SecondaryButton(label: 'Login as admin', onPressed: () => Navigator.pushReplacementNamed(context, '/admin')),
        TextButton(onPressed: () => Navigator.pushNamed(context, '/forgot-password'), child: const Text('Forgot password?')),
        TextButton(onPressed: () => Navigator.pushNamed(context, '/register'), child: const Text('Create account')),
      ]);
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Create Account', children: [
        AppTextField(label: 'Full name'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Phone number'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Email'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Password', obscureText: true),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Register'),
      ]);
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Forgot Password', children: [
        Text('OTP integration placeholder.'),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Phone or email'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Send OTP'),
      ]);
}
