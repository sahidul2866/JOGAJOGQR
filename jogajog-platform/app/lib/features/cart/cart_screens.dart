import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(title: 'Cart', children: [
      const InfoPanel(
          icon: Icons.shopping_cart,
          title: 'Review your cart',
          message:
              'Update quantities, apply coupon, and continue to checkout.'),
      if (store.cart.isEmpty)
        const EmptyStateWidget(
            title: 'Cart is empty',
            message: 'Add QR products from the shop to start checkout.',
            icon: Icons.shopping_cart_outlined)
      else
        ...store.cart.map((line) => CartItemTile(
              product: line.product,
              quantity: line.quantity,
              onIncrement: () {
                store.updateQuantity(line.product, line.quantity + 1);
                setState(() {});
              },
              onDecrement: () {
                store.updateQuantity(line.product, line.quantity - 1);
                setState(() {});
              },
              onRemove: () {
                store.updateQuantity(line.product, 0);
                setState(() {});
              },
            )),
      const Card(
          child: ListTile(
              leading: Icon(Icons.local_offer),
              title: Text('Coupon'),
              subtitle: Text('Apply a discount code during checkout.'))),
      PriceSummaryCard(
          subtotal: store.cartSubtotal,
          discount: store.couponDiscount,
          deliveryCharge: store.deliveryCharge),
      PrimaryButton(
          label: 'Checkout',
          onPressed: () => Navigator.pushNamed(context, '/checkout')),
    ]);
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final addressController =
      TextEditingController(text: 'House 12, Road 3, Dhanmondi, Dhaka');
  final couponController = TextEditingController(text: 'JOGAJOG10');

  @override
  void dispose() {
    addressController.dispose();
    couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(title: 'Checkout', children: [
      const InfoPanel(
          icon: Icons.lock,
          title: 'Secure checkout',
          message:
              'Payment gateway integration will connect approved SSLCommerz, bKash, or Nagad accounts.'),
      const SectionHeader(title: 'Delivery address'),
      AppTextField(
          label: 'Delivery address',
          maxLines: 3,
          controller: addressController),
      const Card(
          child: ListTile(
              leading: Icon(Icons.location_on),
              title: Text('Saved address placeholder'),
              subtitle: Text('House 12, Road 3, Dhanmondi, Dhaka'),
              trailing: StatusBadge(label: 'Default'))),
      const SizedBox(height: AppSpacing.md),
      const SectionHeader(title: 'Coupon'),
      AppTextField(label: 'Coupon code', controller: couponController),
      const SizedBox(height: AppSpacing.sm),
      SecondaryButton(
          label: 'Apply coupon',
          onPressed: () {
            store.applyCoupon(couponController.text);
            setState(() {});
          }),
      InfoPanel(
          icon: Icons.local_offer,
          title: store.couponCode == null ? 'Coupon hint' : 'Coupon applied',
          message: store.lastMessage ?? 'Try JOGAJOG10 for launch discount.',
          accentColor: AppColors.accent),
      const SizedBox(height: AppSpacing.md),
      const SectionHeader(title: 'Payment method'),
      const Card(
          child: ListTile(
              leading: Icon(Icons.payments),
              title: Text('SSLCommerz / bKash / Nagad'),
              subtitle: Text('Payment integration placeholder'),
              trailing: StatusBadge(label: 'Pending'))),
      PriceSummaryCard(
          subtotal: store.cartSubtotal,
          discount: store.couponDiscount,
          deliveryCharge: store.deliveryCharge),
      const SizedBox(height: AppSpacing.lg),
      PrimaryButton(
          label: 'Place order',
          onPressed: () async {
            final ok = await store.placeOrder(addressController.text);
            if (!context.mounted) return;
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(store.lastMessage ?? 'Checkout updated')));
            if (ok) Navigator.pushReplacementNamed(context, '/orders');
          }),
    ]);
  }
}
