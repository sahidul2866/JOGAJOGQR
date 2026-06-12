import 'package:flutter/material.dart';

import '../../features/admin/admin_screens.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/cart/cart_screens.dart';
import '../../features/dashboard/dashboard_screens.dart';
import '../../features/home/home_screens.dart';
import '../../features/legal/legal_screens.dart';
import '../../features/notifications/notification_screens.dart';
import '../../features/orders/order_screens.dart';
import '../../features/profile/profile_screens.dart';
import '../../features/qr/qr_screens.dart';
import '../../features/shop/shop_screens.dart';
import '../../features/support/support_screens.dart';
import '../../features/visitor_security/visitor_security_screens.dart';
import '../../shared/models/app_models.dart';
import '../../shared/state/demo_store.dart';

class AppRoute {
  static const splash = '/';
}

class AppRouter {
  static final routes = <String, WidgetBuilder>{
    '/': (_) => const SplashScreen(),
    '/onboarding': (_) => const OnboardingScreen(),
    '/login': (_) => const LoginScreen(),
    '/register': (_) => const RegisterScreen(),
    '/forgot-password': (_) => const ForgotPasswordScreen(),
    '/otp-verification': (_) => const OtpVerificationScreen(),
    '/reset-password': (_) => const ResetPasswordScreen(),
    '/security-login': (_) => const SecurityLoginScreen(),
    '/admin-login': (_) => const AdminLoginScreen(),
    '/home': (_) => const PublicHomeScreen(),
    '/demo': (_) => const DemoVideoScreen(),
    '/products': (_) => const ProductListScreen(),
    '/product-details': (_) => const ProductDetailsScreen(),
    '/cart': (_) => const CartScreen(),
    '/checkout': (_) => const CheckoutScreen(),
    '/orders': (_) => const OrderTrackingScreen(),
    '/qr-scanner': (_) => const QRScannerScreen(),
    '/dashboard': (_) => const UserDashboardScreen(),
    '/my-qr-codes': (_) => const MyQRCodesScreen(),
    '/qr-analytics': (_) => const QRAnalyticsScreen(),
    '/qr-activation': (_) => const QRActivationScreen(),
    '/qr-profile-edit': (_) => const QRProfileEditScreen(),
    '/profile': (_) => const ProfileManagementScreen(),
    '/notifications': (_) => const NotificationsScreen(),
    '/support': (_) => const SupportScreen(),
    '/social-follow': (_) => const SocialFollowScreen(),
    '/legal': (_) => const LegalPagesScreen(),
    '/visitor-entry': (_) => _securityGuard(const VisitorEntryFormScreen()),
    '/visitor-photo': (_) => _securityGuard(const VisitorPhotoCaptureScreen()),
    '/visitor-list': (_) => _securityGuard(const VisitorListScreen()),
    '/visitor-details': (_) => _securityGuard(const VisitorDetailsScreen()),
    '/visitor-checkout': (_) => _securityGuard(const VisitorCheckoutScreen()),
    '/emergency-alert': (_) => _securityGuard(const EmergencyAlertScreen()),
    '/admin': (_) => _adminGuard(const AdminDashboardScreen()),
    '/admin/users': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'User Management')),
    '/admin/products': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Product Management')),
    '/admin/categories': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Category Management')),
    '/admin/orders': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Order Management')),
    '/admin/qr-codes': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'QR Code Management')),
    '/admin/qr-activation': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'QR Activation Management')),
    '/admin/visitor-logs': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Visitor Log Management')),
    '/admin/security-staff': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Security Staff Management')),
    '/admin/notifications': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Notification Management')),
    '/admin/coupons': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Coupon Management')),
    '/admin/banners': (_) =>
        _adminGuard(const AdminCrudScreen(title: 'Banner Management')),
    '/admin/reports': (_) => _adminGuard(const AdminReportsScreen()),
    '/admin/settings': (_) => _adminGuard(const AdminSettingsScreen()),
  };

  static Widget _adminGuard(Widget child) =>
      DemoStore.instance.currentRole.canUseAdmin ? child : const LoginScreen();

  static Widget _securityGuard(Widget child) =>
      DemoStore.instance.currentRole.canManageSecurity
          ? child
          : const SecurityLoginScreen();
}
