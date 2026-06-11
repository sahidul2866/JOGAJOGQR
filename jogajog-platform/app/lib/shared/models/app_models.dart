enum UserRole { publicUser, registeredUser, securityStaff, admin, superAdmin }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.publicUser => 'Public User',
        UserRole.registeredUser => 'Registered User',
        UserRole.securityStaff => 'Security Staff',
        UserRole.admin => 'Admin',
        UserRole.superAdmin => 'Super Admin',
      };

  bool get canUseAdmin => this == UserRole.admin || this == UserRole.superAdmin;
  bool get canManageSecurity => this == UserRole.securityStaff || canUseAdmin;
}

class Product {
  const Product(this.name, this.price, this.discountPrice, this.category);
  final String name;
  final int price;
  final int? discountPrice;
  final String category;
}

class QRProfile {
  const QRProfile(this.title, this.serial, this.type, this.isActive, this.scans);
  final String title;
  final String serial;
  final String type;
  final bool isActive;
  final int scans;
}

class VisitorLog {
  const VisitorLog(this.name, this.phone, this.destination, this.status);
  final String name;
  final String phone;
  final String destination;
  final String status;
}

class MockData {
  static const products = [
    Product('Car QR eTag', 1200, 999, 'Vehicle'),
    Product('House Ring QR', 1500, null, 'Home'),
    Product('Lost & Found QR Sticker', 350, 299, 'Safety'),
  ];

  static const qrs = [
    QRProfile('My Car QR', 'JQ-CAR-00091', 'Vehicle owner contact', true, 128),
    QRProfile('House Emergency QR', 'JQ-HOME-00412', 'Emergency contact', false, 0),
  ];

  static const visitors = [
    VisitorLog('Rahim Uddin', '+8801710000000', 'Flat A-5', 'Inside'),
    VisitorLog('Mita Akter', '+8801810000000', 'Office 301', 'Checked out'),
  ];
}
