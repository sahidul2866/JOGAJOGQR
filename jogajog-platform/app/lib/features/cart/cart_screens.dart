import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'Cart', children: [
        ...MockData.products.take(2).map((p) => Card(child: ListTile(title: Text(p.name), subtitle: const Text('Qty: 1'), trailing: const Text('BDT 999')))),
        const Divider(),
        const ListTile(title: Text('Subtotal'), trailing: Text('BDT 1,998')),
        const ListTile(title: Text('Discount'), trailing: Text('BDT 100')),
        const ListTile(title: Text('Delivery charge'), trailing: Text('BDT 80')),
        const ListTile(title: Text('Total'), trailing: Text('BDT 1,978')),
        PrimaryButton(label: 'Checkout', onPressed: () => Navigator.pushNamed(context, '/checkout')),
      ]);
}

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Checkout', children: [
        AppTextField(label: 'Delivery address', maxLines: 3),
        SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Coupon code'),
        SizedBox(height: AppSpacing.md),
        Text('Payment gateway placeholder.'),
        SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Place order'),
      ]);
}
