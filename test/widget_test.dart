import 'package:flutter_test/flutter_test.dart';

import 'package:dreas_adornments/app.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const DreasAdornmentsApp());
    await tester.pump();
    expect(find.text('Loading your shop…'), findsOneWidget);
  });
}
