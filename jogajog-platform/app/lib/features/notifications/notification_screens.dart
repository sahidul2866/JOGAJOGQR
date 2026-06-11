import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Notifications', role: UserRole.registeredUser, children: [
        Card(child: ListTile(leading: Icon(Icons.notifications), title: Text('QR scanned'), subtitle: Text('Your Car QR was scanned today.'))),
        Card(child: ListTile(leading: Icon(Icons.local_shipping), title: Text('Order update'), subtitle: Text('Order JJ-10024 is processing.'))),
      ]);
}
