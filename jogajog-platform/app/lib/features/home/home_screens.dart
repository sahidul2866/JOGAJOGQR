import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../shared/models/app_models.dart';
import '../../shared/widgets/app_widgets.dart';

class PublicHomeScreen extends StatelessWidget {
  const PublicHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(title: 'Jogajog', selectedIndex: 0, children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('QR safety, e-commerce, and visitor management', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              const Text('Browse products, activate QR profiles, scan codes, track orders, and manage building visitors.'),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: 'Shop products', onPressed: () => Navigator.pushNamed(context, '/products')),
            ]),
          ),
        ),
        SectionHeader(title: 'Featured products', actionLabel: 'View all', onAction: () => Navigator.pushNamed(context, '/products')),
        ...MockData.products.take(2).map((p) => ProductCard(product: p, onTap: () => Navigator.pushNamed(context, '/product-details'))),
        const SectionHeader(title: 'Quick actions'),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          ActionChip(label: const Text('Watch demo'), onPressed: () => Navigator.pushNamed(context, '/demo')),
          ActionChip(label: const Text('Scan QR'), onPressed: () => Navigator.pushNamed(context, '/qr-scanner')),
          ActionChip(label: const Text('Support'), onPressed: () => Navigator.pushNamed(context, '/support')),
          ActionChip(label: const Text('Login'), onPressed: () => Navigator.pushNamed(context, '/login')),
        ]),
      ]);
}

class DemoVideoScreen extends StatelessWidget {
  const DemoVideoScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Watch Demo', children: [
        AspectRatio(aspectRatio: 16 / 9, child: Card(child: Center(child: Icon(Icons.play_circle, size: 64)))),
        SizedBox(height: AppSpacing.md),
        Text('YouTube embed or external link placeholder.'),
      ]);
}
