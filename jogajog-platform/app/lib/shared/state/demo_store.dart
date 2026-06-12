import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../mock/mock_data.dart';
import '../models/app_models.dart';

class DemoUser {
  DemoUser({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.status = 'Active',
    this.id = 0,
  });

  int id;
  String name;
  String email;
  String phone;
  String password;
  UserRole role;
  String status;
}

class CartLine {
  CartLine(this.product, this.quantity, [this.id = 0]);
  Product product;
  int quantity;
  int id;
}

class DemoOrder {
  DemoOrder({
    required this.number,
    required this.items,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.address,
    this.id = 0,
  });

  int id;
  String number;
  List<CartLine> items;
  int total;
  String status;
  String paymentStatus;
  String address;
}

class DemoStore extends ChangeNotifier {
  DemoStore._() {
    unawaited(loadPublicData());
  }

  static final DemoStore instance = DemoStore._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  final users = <DemoUser>[
    DemoUser(
        name: 'Rahim Uddin',
        email: 'rahim@jogajog.local',
        phone: '01700000002',
        password: 'secret123',
        role: UserRole.registeredUser),
    DemoUser(
        name: 'Guard Amin',
        email: 'guard@jogajog.local',
        phone: '01700000003',
        password: 'secret123',
        role: UserRole.securityStaff),
    DemoUser(
        name: 'Jogajog Admin',
        email: 'admin@jogajog.local',
        phone: '01700000001',
        password: 'secret123',
        role: UserRole.admin),
  ];

  var products = List<Product>.from(MockData.products);
  var qrs = List<QRProfile>.from(MockData.qrs);
  var visitors = List<VisitorLog>.from(MockData.visitors);
  var notifications = List<NotificationItem>.from(MockData.notifications);
  final cart = <CartLine>[];
  final orders = <DemoOrder>[];
  final banners = <String>['Bangladesh Launch Offer'];
  final coupons = <String, int>{'JOGAJOG10': 100};
  final emergencyAlerts = <String>[];

  DemoUser? currentUser;
  String? accessToken;
  String? couponCode;
  String? lastMessage;
  int _couponDiscount = 0;

  UserRole get currentRole => currentUser?.role ?? UserRole.publicUser;
  bool get isLoggedIn => currentUser != null && accessToken != null;
  bool get isAdmin => currentRole.canUseAdmin;
  bool get isSecurity => currentRole.canManageSecurity;
  int get unreadNotifications => notifications.where((n) => !n.isRead).length;
  int get cartSubtotal => cart.fold(
      0,
      (total, line) =>
          total +
          (line.product.discountPrice ?? line.product.price) * line.quantity);
  int get couponDiscount => _couponDiscount;
  int get deliveryCharge => cart.isEmpty ? 0 : 80;
  int get cartTotal =>
      (cartSubtotal - couponDiscount + deliveryCharge).clamp(0, 999999);
  int get activeQrCount => qrs.where((qr) => qr.isActive).length;
  int get totalQrScans => qrs.fold(0, (total, qr) => total + qr.scans);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      };

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = auth ? _headers : {'Content-Type': 'application/json'};
    final encodedBody = body == null ? null : jsonEncode(body);
    final response = switch (method) {
      'GET' => await http.get(uri, headers: headers),
      'POST' => await http.post(uri, headers: headers, body: encodedBody),
      'PATCH' => await http.patch(uri, headers: headers, body: encodedBody),
      'DELETE' => await http.delete(uri, headers: headers),
      _ => throw ArgumentError('Unsupported method $method'),
    };

    if (response.statusCode >= 400) {
      var message = 'Request failed (${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['detail'] != null) {
          message = decoded['detail'].toString();
        }
      } catch (_) {
        if (response.body.isNotEmpty) message = response.body;
      }
      throw Exception(message);
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  Future<void> loadPublicData() async {
    try {
      await Future.wait([loadProducts(), loadBanners()]);
    } catch (_) {
      // Keep bundled sample data visible when the API is temporarily offline.
    }
  }

  Future<void> loadProducts() async {
    final data = await _request('GET', '/products', auth: false) as List;
    products = data.map((item) => _productFromJson(item)).toList();
    notifyListeners();
  }

  Future<void> loadBanners() async {
    final data = await _request('GET', '/banners', auth: false) as List;
    banners
      ..clear()
      ..addAll(data.map((item) => item['title'].toString()));
    notifyListeners();
  }

  Future<void> loadSessionData() async {
    await Future.wait([
      loadProducts(),
      loadCart(),
      loadOrders(),
      loadQrs(),
      loadNotifications(),
      if (currentRole.canManageSecurity) loadVisitors(),
      if (currentRole.canUseAdmin) loadUsers(),
    ]);
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      await _request('POST', '/auth/register', auth: false, body: {
        'full_name': name,
        'email': email,
        'phone': phone,
        'password': password,
      });
      return login(email, password);
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String username, String password,
      {UserRole? requiredRole}) async {
    try {
      final data = await _request('POST', '/auth/login', auth: false, body: {
        'username': username,
        'password': password,
      }) as Map<String, dynamic>;
      final user =
          _userFromJson(data['user'] as Map<String, dynamic>, password);
      if (requiredRole != null) {
        final allowed = requiredRole == UserRole.admin
            ? user.role.canUseAdmin
            : requiredRole == UserRole.securityStaff
                ? user.role.canManageSecurity
                : user.role == requiredRole;
        if (!allowed) {
          lastMessage = 'This account does not have permission for that area.';
          notifyListeners();
          return false;
        }
      }
      currentUser = user;
      accessToken = data['access_token'].toString();
      _upsertUser(user);
      lastMessage = 'Logged in as ${user.name}.';
      await loadSessionData();
      notifyListeners();
      return true;
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void logout() {
    currentUser = null;
    accessToken = null;
    cart.clear();
    orders.clear();
    _couponDiscount = 0;
    couponCode = null;
    lastMessage = 'Logged out successfully.';
    notifyListeners();
  }

  Future<void> updateProfile(
      {String? name, String? phone, String? email}) async {
    if (!isLoggedIn) return;
    try {
      final data = await _request('PATCH', '/users/me', body: {
        'full_name': name,
        'email': email,
        'phone': phone,
      }) as Map<String, dynamic>;
      currentUser = _userFromJson(data, currentUser?.password ?? '');
      _upsertUser(currentUser!);
      lastMessage = 'Profile updated.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    try {
      await _request('POST', '/auth/change-password', body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });
      if (currentUser != null) currentUser!.password = newPassword;
      lastMessage = 'Password changed.';
      notifyListeners();
      return true;
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String username, String newPassword) async {
    try {
      await _request('POST', '/auth/reset-password', auth: false, body: {
        'username': username,
        'new_password': newPassword,
      });
      lastMessage = 'Password reset successfully.';
      notifyListeners();
      return true;
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> loadUsers() async {
    final data = await _request('GET', '/users') as List;
    users
      ..clear()
      ..addAll(data.map((item) => _userFromJson(item, 'secret123')));
    notifyListeners();
  }

  Future<void> loadCart() async {
    if (!isLoggedIn) return;
    final data = await _request('GET', '/cart') as List;
    cart
      ..clear()
      ..addAll(data.map((item) => CartLine(
          _productFromJson(item['product'] as Map<String, dynamic>),
          _int(item['quantity']),
          _int(item['id']))));
    notifyListeners();
  }

  Future<void> addToCart(Product product) async {
    try {
      await _request('POST', '/cart',
          body: {'product_id': product.id, 'quantity': 1});
      await loadCart();
      lastMessage = '${product.name} added to cart.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> updateQuantity(Product product, int quantity) async {
    final line =
        cart.where((item) => item.product.id == product.id).firstOrNull;
    if (line == null) return;
    try {
      if (quantity <= 0) {
        await _request('DELETE', '/cart/${line.id}');
      } else {
        await _request('PATCH', '/cart/${line.id}',
            body: {'quantity': quantity});
      }
      await loadCart();
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> applyCoupon(String code) async {
    try {
      final normalized = code.trim().toUpperCase();
      final data = await _request('POST', '/coupons/apply', auth: false, body: {
        'code': normalized,
        'subtotal': cartSubtotal.toString(),
      }) as Map<String, dynamic>;
      if (data['valid'] != true) {
        couponCode = null;
        _couponDiscount = 0;
        lastMessage = data['message']?.toString() ?? 'Coupon is not valid.';
        notifyListeners();
        return false;
      }
      couponCode = normalized;
      _couponDiscount = _moneyToInt(data['discount_amount']);
      lastMessage = data['message']?.toString() ?? '$normalized applied.';
      notifyListeners();
      return true;
    } catch (error) {
      couponCode = null;
      _couponDiscount = 0;
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> placeOrder(String address) async {
    if (cart.isEmpty) {
      lastMessage = 'Cart is empty.';
      notifyListeners();
      return false;
    }
    try {
      await _request('POST', '/orders', body: {
        'delivery_address':
            address.trim().isEmpty ? 'House 12, Road 3, Dhaka' : address.trim(),
        'delivery_charge': deliveryCharge.toString(),
        'discount_amount': couponDiscount.toString(),
      });
      couponCode = null;
      _couponDiscount = 0;
      await Future.wait([loadOrders(), loadCart()]);
      lastMessage = 'Order placed successfully.';
      notifyListeners();
      return true;
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> loadOrders() async {
    if (!isLoggedIn) return;
    final data = await _request('GET', '/orders') as List;
    orders
      ..clear()
      ..addAll(data.map((item) => _orderFromJson(item)));
    notifyListeners();
  }

  Future<void> updateOrderStatus(DemoOrder order, String status) async {
    try {
      await _request(
          'PATCH', '/orders/${order.id}/status?order_status=$status');
      await loadOrders();
      lastMessage = 'Order status updated.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> loadQrs() async {
    if (!isLoggedIn) return;
    final data = await _request('GET', '/qr') as List;
    final loaded = <QRProfile>[];
    for (final item in data) {
      final qr = await _qrFromJson(item as Map<String, dynamic>);
      loaded.add(qr);
    }
    qrs = loaded;
    notifyListeners();
  }

  Future<void> activateQr(String serial, String title) async {
    try {
      await _request('POST', '/qr/activate', body: {'qr_serial': serial});
      await loadQrs();
      lastMessage = 'QR activated successfully.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> updateQrProfile(QRProfile qr, String title, String type) async {
    try {
      await _request('PATCH', '/qr/${qr.id}', body: {
        'title': title.trim().isEmpty ? qr.title : title.trim(),
        'target_value': type.trim().isEmpty ? qr.type : type.trim(),
      });
      await loadQrs();
      lastMessage = 'QR profile updated.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> recordQrScan(QRProfile qr) async {
    try {
      await _request('POST', '/qr/scan', auth: false, body: {
        'qr_serial': qr.serial,
        'device_info': 'Flutter app',
        'approximate_location': 'Dhaka',
        'scan_source': 'APP',
      });
      await loadQrs();
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> loadVisitors() async {
    if (!isSecurity) return;
    final data = await _request('GET', '/visitors') as List;
    visitors = data.map((item) => _visitorFromJson(item)).toList();
    notifyListeners();
  }

  Future<void> addVisitor(VisitorLog visitor) async {
    try {
      await _request('POST', '/visitors', body: {
        'visitor_name': visitor.name,
        'visitor_phone': visitor.phone,
        'vehicle_registration_number': visitor.vehicle,
        'destination_type': 'Building',
        'destination_details': visitor.destination,
        'visiting_person': visitor.host,
        'notes': 'Created from Jogajog app',
      });
      await loadVisitors();
      lastMessage = 'Visitor entry saved.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> checkoutVisitor(VisitorLog visitor) async {
    try {
      await _request('PATCH', '/visitors/${visitor.id}/checkout');
      await loadVisitors();
      lastMessage = 'Visitor checked out.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> addEmergencyAlert(String message) async {
    try {
      final uriMessage = Uri.encodeQueryComponent(
          message.trim().isEmpty ? 'Emergency alert created' : message.trim());
      await _request('POST', '/visitors/emergency-alert?message=$uriMessage');
      emergencyAlerts.insert(0, message);
      lastMessage = 'Emergency alert recorded.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> loadNotifications() async {
    if (!isLoggedIn) return;
    final data = await _request('GET', '/notifications') as List;
    notifications = data.map((item) => _notificationFromJson(item)).toList();
    notifyListeners();
  }

  Future<void> markNotificationsRead() async {
    try {
      await _request('PATCH', '/notifications/read-all');
      await loadNotifications();
      lastMessage = 'Notifications marked as read.';
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> adminCreateFor(String moduleTitle) async {
    try {
      if (moduleTitle.contains('Product')) {
        await _request('POST', '/products', body: {
          'name': 'Demo Smart QR Card ${DateTime.now().millisecondsSinceEpoch}',
          'slug': 'demo-smart-qr-card-${DateTime.now().millisecondsSinceEpoch}',
          'short_description': 'Admin-created QR product',
          'description': 'Admin-created QR product',
          'price': '800.00',
          'discount_price': '699.00',
          'stock_quantity': 50,
          'status': 'ACTIVE',
        });
        await loadProducts();
        lastMessage = 'Product created.';
      } else if (moduleTitle.contains('Category')) {
        final slug = 'demo-qr-${DateTime.now().millisecondsSinceEpoch}';
        await _request('POST', '/products/categories',
            body: {'name': 'Demo QR', 'slug': slug, 'status': 'ACTIVE'});
        lastMessage = 'Category created.';
      } else if (moduleTitle.contains('Order')) {
        if (orders.isNotEmpty) await updateOrderStatus(orders.first, 'Shipped');
        lastMessage = 'Latest order status updated.';
      } else if (moduleTitle.contains('QR Code')) {
        final serial = 'JQ-ADMIN-${DateTime.now().millisecondsSinceEpoch}';
        await _request('POST', '/qr', body: {
          'qr_serial': serial,
          'qr_type': 'ADMIN_GENERATED',
          'title': 'Admin Created QR',
          'target_type': 'PHONE_CALL',
          'target_value': currentUser?.phone ?? '01700000001',
        });
        await loadQrs();
        lastMessage = 'QR code created.';
      } else if (moduleTitle.contains('Activation')) {
        if (qrs.isNotEmpty) {
          await _request('PATCH', '/qr/${qrs.first.id}',
              body: {'activation_status': 'ACTIVE'});
          await loadQrs();
        }
        lastMessage = 'QR code activated.';
      } else if (moduleTitle.contains('Notification')) {
        await _request('POST', '/notifications', body: {
          'title': 'Admin notice',
          'message': 'This notification was sent from the admin panel.',
          'notification_type': 'GENERAL',
        });
        await loadNotifications();
        lastMessage = 'Notification sent.';
      } else if (moduleTitle.contains('Coupon')) {
        final code = 'DEMO${DateTime.now().second}';
        await _request('POST', '/coupons', body: {
          'code': code,
          'discount_type': 'FIXED',
          'discount_value': '50.00',
          'minimum_order_amount': '0.00',
          'status': 'ACTIVE',
        });
        coupons[code] = 50;
        lastMessage = 'Coupon $code created.';
      } else if (moduleTitle.contains('Banner')) {
        await _request('POST', '/banners', body: {
          'title': 'Demo Home Banner',
          'link_type': 'PRODUCT_LIST',
          'link_value': '/products',
          'display_order': 1,
          'status': 'ACTIVE',
        });
        await loadBanners();
        lastMessage = 'Banner created.';
      } else if (moduleTitle.contains('User') ||
          moduleTitle.contains('Security Staff')) {
        await _request('POST', '/users', body: {
          'full_name': moduleTitle.contains('Security Staff')
              ? 'Demo Guard'
              : 'Demo Customer',
          'email': 'demo${DateTime.now().millisecondsSinceEpoch}@jogajog.local',
          'phone':
              '017${DateTime.now().millisecondsSinceEpoch.toString().substring(5, 13)}',
          'password': 'secret123',
          'role': moduleTitle.contains('Security Staff')
              ? 'SECURITY_STAFF'
              : 'REGISTERED_USER',
        });
        await loadUsers();
        lastMessage = 'User created.';
      } else {
        lastMessage = 'Admin action completed.';
      }
    } catch (error) {
      lastMessage = error.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Product _productFromJson(Map<String, dynamic> json) => Product(
        json['name']?.toString() ?? 'Product',
        _moneyToInt(json['price']),
        json['discount_price'] == null
            ? null
            : _moneyToInt(json['discount_price']),
        json['category'] is Map
            ? json['category']['name']?.toString() ?? 'QR Product'
            : 'QR Product',
        _statusLabel(json['status']?.toString() ?? 'ACTIVE'),
        _int(json['id']),
      );

  DemoUser _userFromJson(Map<String, dynamic> json, String password) =>
      DemoUser(
        id: _int(json['id']),
        name: json['full_name']?.toString() ?? 'Jogajog User',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        password: password,
        role: _roleFromApi(json['role']?.toString() ?? 'REGISTERED_USER'),
        status: _statusLabel(json['status']?.toString() ?? 'ACTIVE'),
      );

  DemoOrder _orderFromJson(Map<String, dynamic> json) => DemoOrder(
        id: _int(json['id']),
        number: json['order_number']?.toString() ?? 'JJ-ORDER',
        items: ((json['items'] as List?) ?? [])
            .map((item) => CartLine(
                Product(
                    item['product_name']?.toString() ?? 'Product',
                    _moneyToInt(item['unit_price']),
                    null,
                    'QR Product',
                    'Ordered',
                    _int(item['product_id'])),
                _int(item['quantity'])))
            .toList(),
        total: _moneyToInt(json['total_amount']),
        status: _statusLabel(json['order_status']?.toString() ?? 'PROCESSING'),
        paymentStatus:
            _statusLabel(json['payment_status']?.toString() ?? 'UNPAID'),
        address: json['delivery_address']?.toString() ?? 'Dhaka',
      );

  Future<QRProfile> _qrFromJson(Map<String, dynamic> json) async {
    var scans = 0;
    var lastScan = 'Not scanned yet';
    try {
      final analytics =
          await _request('GET', '/qr/${json['id']}/analytics') as Map;
      scans = _int(analytics['total_scans']);
      lastScan = analytics['last_scan']?.toString() ?? lastScan;
    } catch (_) {
      // Admin can list QR owned by others; analytics may be restricted by role.
    }
    return QRProfile(
      json['title']?.toString() ?? 'Jogajog QR',
      json['qr_serial']?.toString() ?? '',
      json['target_value']?.toString() ?? json['qr_type']?.toString() ?? 'QR',
      json['activation_status']?.toString() == 'ACTIVE',
      scans,
      lastScan,
      _int(json['id']),
    );
  }

  VisitorLog _visitorFromJson(dynamic item) => VisitorLog(
        item['visitor_name']?.toString() ?? 'Visitor',
        item['visitor_phone']?.toString() ?? '',
        item['destination_details']?.toString() ?? '',
        _statusLabel(item['entry_status']?.toString() ?? 'CHECKED_IN'),
        _formatTime(item['time_in']),
        item['time_out'] == null ? 'Pending' : _formatTime(item['time_out']),
        item['vehicle_registration_number']?.toString() ?? 'No vehicle',
        item['visiting_person']?.toString() ?? 'Host',
        _int(item['id']),
      );

  NotificationItem _notificationFromJson(dynamic item) => NotificationItem(
        item['title']?.toString() ?? 'Notification',
        item['message']?.toString() ?? '',
        _formatTime(item['created_at']),
        item['is_read'] == true,
        _int(item['id']),
      );

  void _upsertUser(DemoUser user) {
    final index = users
        .indexWhere((item) => item.id == user.id || item.email == user.email);
    if (index == -1) {
      users.add(user);
    } else {
      users[index] = user;
    }
  }

  UserRole _roleFromApi(String role) => switch (role) {
        'ADMIN' => UserRole.admin,
        'SUPER_ADMIN' => UserRole.superAdmin,
        'SECURITY_STAFF' => UserRole.securityStaff,
        'REGISTERED_USER' => UserRole.registeredUser,
        _ => UserRole.publicUser,
      };

  String _statusLabel(String value) => value
      .split('_')
      .map((part) => part.isEmpty
          ? part
          : '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
      .join('-')
      .replaceAll('Checked-In', 'Checked-in')
      .replaceAll('Checked-Out', 'Checked-out');

  String _formatTime(dynamic value) {
    if (value == null) return 'Pending';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();
    final local = parsed.toLocal();
    final hour =
        local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  int _moneyToInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.round();
    return double.tryParse(value.toString())?.round() ?? 0;
  }

  int _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
