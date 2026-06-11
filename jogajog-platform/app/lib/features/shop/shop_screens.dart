import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'Shop', selectedIndex: 1, children: [
        const AppTextField(label: 'Search products'),
        const SizedBox(height: AppSpacing.md),
        ...MockData.products.map((p) => ProductCard(product: p, onTap: () => Navigator.pushNamed(context, '/product-details'))),
      ]);
}

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScreen(title: 'Product Details', children: [
        const AspectRatio(aspectRatio: 1.7, child: Card(child: Center(child: Icon(Icons.qr_code_2, size: 72)))),
        Text('Car QR eTag', style: Theme.of(context).textTheme.titleLarge),
        const Text('QR-based contact and emergency information product for vehicles.'),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Buy now', onPressed: () => Navigator.pushNamed(context, '/checkout')),
        SecondaryButton(label: 'Add to cart', onPressed: () => Navigator.pushNamed(context, '/cart')),
      ]);
}
