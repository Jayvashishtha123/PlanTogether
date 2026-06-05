import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:plantogether/app/app.dart';

void main() {
  testWidgets('PlanTogether app renders dashboard shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PlanTogetherApp()));
    await tester.pumpAndSettle();

    expect(find.text('PlanTogether'), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
  });
}
