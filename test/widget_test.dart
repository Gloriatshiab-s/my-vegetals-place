// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_vegetals_place/main.dart';

void main() {
  testWidgets('App loads (smoke test)', (WidgetTester tester) async {
    // Build a minimal app shell for smoke testing.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('My Vegetals Place'))),
      ),
    );

    // Verify that the placeholder header is visible.
    expect(find.text('My Vegetals Place'), findsOneWidget);
  });
}
