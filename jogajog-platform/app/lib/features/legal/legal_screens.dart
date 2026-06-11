import 'package:flutter/material.dart';

import '../../shared/widgets/app_widgets.dart';

class LegalPagesScreen extends StatelessWidget {
  const LegalPagesScreen({super.key});
  @override
  Widget build(BuildContext context) => const AppScreen(title: 'Legal & Information', children: [
        Card(child: ListTile(title: Text('Terms and Conditions'), subtitle: Text('Placeholder content'))),
        Card(child: ListTile(title: Text('Privacy Policy'), subtitle: Text('Placeholder content'))),
        Card(child: ListTile(title: Text('Refund Policy'), subtitle: Text('Placeholder content'))),
        Card(child: ListTile(title: Text('About Us'), subtitle: Text('Jogajog overview placeholder'))),
        Card(child: ListTile(title: Text('Contact Information'), subtitle: Text('Company contact placeholder'))),
      ]);
}
