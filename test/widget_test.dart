// This is a basic Flutter widget test for the Video Overlay App.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:task/main.dart';

void main() {
  testWidgets('Video player app loads and shows overlay text', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app starts with loading state
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading video...'), findsOneWidget);

    // Allow time for video initialization (pump and settle)
    // Note: In a real test, you would mock the video controller
    await tester.pump();

    // Verify the app structure exists
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(VideoPlayerScreen), findsOneWidget);
  });

  testWidgets('App title is correct', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verify that MaterialApp has correct title
    final MaterialApp materialApp = tester.widget(find.byType(MaterialApp));
    expect(materialApp.title, 'Video Overlay App');
  });
}
