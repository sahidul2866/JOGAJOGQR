import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/state/demo_store.dart';
import '../../shared/widgets/app_widgets.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return AppScreen(title: 'Shop', selectedIndex: 1, children: [
      const InfoPanel(
          icon: Icons.storefront,
          title: 'Jogajog QR Store',
          message:
              'Choose verified QR products for vehicles, homes, and lost item recovery.'),
      const AppTextField(label: 'Search products'),
      const SizedBox(height: AppSpacing.md),
      const Wrap(spacing: AppSpacing.sm, children: [
        FilterChip(label: Text('All'), selected: true, onSelected: null),
        FilterChip(label: Text('Vehicle'), onSelected: null),
        FilterChip(label: Text('Home'), onSelected: null),
        FilterChip(label: Text('Safety'), onSelected: null),
        FilterChip(label: Text('Discount'), onSelected: null),
      ]),
      const SizedBox(height: AppSpacing.md),
      const InfoPanel(
          icon: Icons.local_offer,
          title: 'Launch offers',
          message: 'Discounts are shown clearly on eligible QR products.',
          accentColor: AppColors.accent),
      const SectionHeader(title: 'Available products'),
      ...store.products.map((p) => ProductCard(
          product: p,
          onTap: () => Navigator.pushNamed(context, '/product-details'),
          onAdd: () {
            store.addToCart(p);
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(store.lastMessage ?? 'Added to cart')));
          })),
    ]);
  }
}

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    final product = store.products.first;
    return AppScreen(title: 'Product Details', children: [
      const AspectRatio(
          aspectRatio: 1.7,
          child: Card(
              child: Center(
                  child: Icon(Icons.qr_code_2,
                      size: 78, color: AppColors.primary)))),
      const SizedBox(height: AppSpacing.md),
      Text(product.name, style: Theme.of(context).textTheme.titleLarge),
      Text(product.category),
      const SizedBox(height: AppSpacing.sm),
      const Row(children: [
        Text('BDT 999',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.primary)),
        SizedBox(width: AppSpacing.sm),
        Text('BDT 1200',
            style: TextStyle(
                color: AppColors.mutedText,
                decoration: TextDecoration.lineThrough)),
      ]),
      const SizedBox(height: AppSpacing.md),
      const Wrap(spacing: AppSpacing.sm, children: [
        StatusBadge(label: 'In stock'),
        StatusBadge(label: 'Discount available'),
        StatusBadge(label: 'QR activation required')
      ]),
      const SizedBox(height: AppSpacing.md),
      const Card(
          child: ListTile(
              leading: Icon(Icons.verified_user),
              title: Text('What is included'),
              subtitle: Text(
                  'Printed QR product, activation serial, emergency contact profile, and scan analytics placeholder.'))),
      const Card(
          child: ListTile(
              leading: Icon(Icons.compare_arrows),
              title: Text('Feature comparison'),
              subtitle: Text(
                  'Vehicle owner contact, WhatsApp message, lost & found, and emergency contact modes.'))),
      const Card(
          child: ListTile(
              leading: Icon(Icons.local_shipping),
              title: Text('Delivery and activation'),
              subtitle: Text(
                  'Delivery address and payment are handled during checkout. QR activation happens after purchase.'))),
      const SizedBox(height: AppSpacing.lg),
      PrimaryButton(
          label: 'Buy now',
          onPressed: () {
            store.addToCart(product);
            Navigator.pushNamed(context, '/checkout');
          }),
      SecondaryButton(
          label: 'Add to cart',
          onPressed: () {
            store.addToCart(product);
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(store.lastMessage ?? 'Added to cart')));
          }),
    ]);
  }
}
