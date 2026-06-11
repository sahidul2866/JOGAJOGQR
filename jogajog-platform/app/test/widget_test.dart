import 'package:flutter_test/flutter_test.dart';

import 'package:jogajog_app/app/jogajog_app.dart';

void main() {
  testWidgets('Jogajog app renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const JogajogApp());

    expect(find.text('Jogajog'), findsOneWidget);
    expect(find.text('Continue public'), findsOneWidget);
    expect(find.text('Login / choose role'), findsOneWidget);
  });
}
