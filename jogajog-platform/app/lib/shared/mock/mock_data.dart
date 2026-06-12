import '../models/app_models.dart';

class MockData {
  static const products = [
    Product('Car QR eTag', 1200, 999, 'Vehicle', 'In stock'),
    Product('House Ring QR', 1500, null, 'Home', 'In stock'),
    Product('Lost & Found QR Sticker', 350, 299, 'Safety', 'Low stock'),
  ];

  static const qrs = [
    QRProfile('My Car QR', 'JQ-CAR-00091', 'Vehicle owner contact', true, 128,
        'Today, 10:42 AM'),
    QRProfile('House Emergency QR', 'JQ-HOME-00412', 'Emergency contact', false,
        0, 'Not scanned yet'),
    QRProfile('Bag Lost & Found QR', 'JQ-LOST-01044', 'Lost and found', true,
        42, 'Yesterday, 8:15 PM'),
  ];

  static const visitors = [
    VisitorLog('Rahim Uddin', '+8801710000000', 'Flat A-5', 'Checked-in',
        '10:10 AM', 'Pending', 'Dhaka Metro GA-11-4587', 'Mr. Karim'),
    VisitorLog('Mita Akter', '+8801810000000', 'Office 301', 'Checked-out',
        '09:20 AM', '11:05 AM', 'No vehicle', 'Accounts team'),
    VisitorLog('Sabbir Hossain', '+8801910000000', 'Flat B-2', 'Pending',
        'Waiting', 'Pending', 'Motorbike DHA-33-7821', 'Ms. Nabila'),
  ];

  static const services = [
    LocalService('Ayesha Mehndi Studio', 'Mehndi artist', 4.8),
    LocalService('Dhaka Event Photography', 'Photographer', 4.7),
    LocalService('Quick Electric Care', 'Electrician', 4.6),
  ];

  static const notifications = [
    NotificationItem('QR scanned', 'Your Car QR was scanned today at 10:42 AM.',
        '10:42 AM', false),
    NotificationItem(
        'Order update', 'Order JJ-10024 is processing.', 'Yesterday', true),
    NotificationItem('Security alert',
        'Emergency alert placeholder for visitor module.', '2 days ago', true),
  ];

  static const adminRows = [
    ['Rahim Uddin', 'Registered customer', 'Active'],
    ['Guard Amin', 'Security staff', 'Active'],
    ['JJ-10024', 'Pending delivery order', 'Processing'],
  ];
}
