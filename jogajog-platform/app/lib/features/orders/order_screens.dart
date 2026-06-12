import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    final orders = store.orders.isEmpty
        ? [
            DemoOrder(
                number: 'JJ-10024',
                items: [],
                total: 1978,
                status: 'Processing',
                paymentStatus: 'Paid',
                address: 'Dhaka')
          ]
        : store.orders;
    final current = orders.first;
    return AppScreen(title: 'Orders', selectedIndex: 3, children: [
      const InfoPanel(
          icon: Icons.receipt_long,
          title: 'Order history',
          message:
              'Track order progress, payment status, delivery address, and tracking number.'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.receipt_long),
                title: Text(current.number),
                subtitle: Text(
                    'Delivery address: ${current.address}\nTotal: ${Formatters.taka(current.total)}')),
            Wrap(spacing: AppSpacing.sm, children: [
              OrderStatusChip(label: current.status),
              OrderStatusChip(label: current.paymentStatus),
              StatusBadge(label: 'Tracking: TRK-${current.number.substring(3)}')
            ]),
            const Divider(),
            const OrderTimelineStep(
                title: 'Order placed',
                subtitle: 'Confirmed by Jogajog',
                isDone: true),
            OrderTimelineStep(
                title: 'Packed',
                subtitle: 'Ready for courier handover',
                isDone: current.status != 'Processing'),
            OrderTimelineStep(
                title: 'Shipped',
                subtitle: 'Waiting for courier update',
                isDone: current.status == 'Shipped' ||
                    current.status == 'Delivered'),
            OrderTimelineStep(
                title: 'Delivered',
                subtitle: 'Delivery confirmation pending',
                isDone: current.status == 'Delivered',
                isLast: true),
          ]),
        ),
      ),
      const SectionHeader(title: 'Order history'),
      ...orders.map((order) => Card(
            child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text(order.number),
                subtitle: Text(
                    '${order.status} | ${order.paymentStatus}\n${Formatters.taka(order.total)}'),
                trailing: StatusBadge(label: order.status)),
          )),
    ]);
  }
}
