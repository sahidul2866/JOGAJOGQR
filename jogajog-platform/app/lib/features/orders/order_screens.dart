import 'package:flutter/material.dart';

import '../../shared/widgets/app_widgets.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Orders', selectedIndex: 3, children: [
        Card(child: ListTile(leading: Icon(Icons.receipt_long), title: Text('JJ-10024'), subtitle: Text('Processing | Paid\nDelivery address: Dhaka\nTimeline: Packed -> Shipped -> Delivered'))),
        Card(child: ListTile(leading: Icon(Icons.receipt_long), title: Text('JJ-10021'), subtitle: Text('Delivered | Paid\nTracking number: TRK-99821'))),
      ]);
}
