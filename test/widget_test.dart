// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';

import 'package:polarity_pulse/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PolarityPulseApp());

    // Verify that the app mounts
    expect(find.byType(PolarityPulseApp), findsOneWidget);
  });
}
