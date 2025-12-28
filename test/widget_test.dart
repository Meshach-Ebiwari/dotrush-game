

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dotrush/main.dart';

void main() {
  testWidgets('DotRush app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DotRushApp());

    // Verify that the app loads and shows the home screen
    expect(find.text('DotRush'), findsOneWidget);
    
    // You can add more specific tests here as the UI develops
    // For example, testing if the Play button exists:
    // expect(find.text('Play'), findsOneWidget);
  });
}
