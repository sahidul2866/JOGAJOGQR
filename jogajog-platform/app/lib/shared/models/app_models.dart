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
  const Product(
      this.name, this.price, this.discountPrice, this.category, this.status,
      [this.id = 0]);
  final int id;
  final String name;
  final int price;
  final int? discountPrice;
  final String category;
  final String status;
}

class QRProfile {
  const QRProfile(this.title, this.serial, this.type, this.isActive, this.scans,
      this.lastScan,
      [this.id = 0]);
  final int id;
  final String title;
  final String serial;
  final String type;
  final bool isActive;
  final int scans;
  final String lastScan;
}

class VisitorLog {
  const VisitorLog(
    this.name,
    this.phone,
    this.destination,
    this.status,
    this.timeIn,
    this.timeOut,
    this.vehicle,
    this.host, [
    this.id = 0,
  ]);
  final int id;
  final String name;
  final String phone;
  final String destination;
  final String status;
  final String timeIn;
  final String timeOut;
  final String vehicle;
  final String host;
}

class LocalService {
  const LocalService(this.name, this.category, this.rating);
  final String name;
  final String category;
  final double rating;
}

class NotificationItem {
  const NotificationItem(this.title, this.message, this.time, this.isRead,
      [this.id = 0]);
  final int id;
  final String title;
  final String message;
  final String time;
  final bool isRead;
}
