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
    '/profile': (_) => const ProfileManagementScreen(),
    '/notifications': (_) => const NotificationsScreen(),
    '/support': (_) => const SupportScreen(),
    '/social-follow': (_) => const SocialFollowScreen(),
    '/legal': (_) => const LegalPagesScreen(),
    '/visitor-entry': (_) => const VisitorEntryFormScreen(),
    '/visitor-photo': (_) => const VisitorPhotoCaptureScreen(),
    '/visitor-list': (_) => const VisitorListScreen(),
    '/visitor-details': (_) => const VisitorDetailsScreen(),
    '/visitor-checkout': (_) => const VisitorCheckoutScreen(),
    '/emergency-alert': (_) => const EmergencyAlertScreen(),
    '/admin': (_) => const AdminDashboardScreen(),
    '/admin/users': (_) => const AdminCrudScreen(title: 'User Management'),
    '/admin/products': (_) => const AdminCrudScreen(title: 'Product Management'),
    '/admin/categories': (_) => const AdminCrudScreen(title: 'Category Management'),
    '/admin/orders': (_) => const AdminCrudScreen(title: 'Order Management'),
    '/admin/qr-codes': (_) => const AdminCrudScreen(title: 'QR Code Management'),
    '/admin/qr-activation': (_) => const AdminCrudScreen(title: 'QR Activation Management'),
    '/admin/visitor-logs': (_) => const AdminCrudScreen(title: 'Visitor Log Management'),
    '/admin/security-staff': (_) => const AdminCrudScreen(title: 'Security Staff Management'),
    '/admin/notifications': (_) => const AdminCrudScreen(title: 'Notification Management'),
    '/admin/coupons': (_) => const AdminCrudScreen(title: 'Coupon Management'),
    '/admin/banners': (_) => const AdminCrudScreen(title: 'Banner Management'),
    '/admin/reports': (_) => const AdminReportsScreen(),
    '/admin/settings': (_) => const AdminSettingsScreen(),
  };
}
