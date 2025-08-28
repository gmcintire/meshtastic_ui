import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtastic_ui/main.dart';

void main() {
  testWidgets('App loads and shows devices screen initially', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MeshtasticApp());

    // Verify that we start on the Devices screen
    expect(find.text('Devices'), findsWidgets);
    
    // Verify Bluetooth UI elements are present
    expect(find.text('Bluetooth is disabled'), findsOneWidget);
    expect(find.text('Enable Bluetooth to scan for devices'), findsOneWidget);
    expect(find.byIcon(Icons.bluetooth), findsWidgets);
  });

  testWidgets('Navigation rail shows all screens', (WidgetTester tester) async {
    await tester.pumpWidget(const MeshtasticApp());

    // Check all navigation items are present
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Nodes'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Waypoints'), findsOneWidget);
    expect(find.text('Telemetry'), findsOneWidget);
    expect(find.text('Devices'), findsWidgets); // Multiple because it's selected
    expect(find.text('Channels'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Can navigate to Messages screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MeshtasticApp());

    // Tap on Messages in navigation
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();

    // Verify we're on Messages screen
    expect(find.text('No messages yet'), findsOneWidget);
    expect(find.text('Connect to a device to start messaging'), findsOneWidget);
  });

  testWidgets('Can navigate to Nodes screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MeshtasticApp());

    // Tap on Nodes in navigation
    await tester.tap(find.text('Nodes'));
    await tester.pumpAndSettle();

    // Verify we're on Nodes screen
    expect(find.text('Mesh Nodes'), findsOneWidget);
    expect(find.text('No nodes discovered'), findsOneWidget);
  });

  testWidgets('Can navigate to Map screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MeshtasticApp());

    // Tap on Map in navigation
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();

    // Verify we're on Map screen
    expect(find.text('Node Map'), findsOneWidget);
    expect(find.text('No node positions available'), findsOneWidget);
  });

  testWidgets('Can navigate to Settings screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MeshtasticApp());

    // Tap on Settings in navigation
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Verify we're on Settings screen
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
  });
}