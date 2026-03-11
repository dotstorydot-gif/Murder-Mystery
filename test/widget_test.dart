import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_the_killer/main.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FindTheKillerApp()));
    expect(find.byType(MaterialApp), findsNothing); // Uses MaterialApp.router
    expect(find.byType(Router), findsOneWidget);
  });
}
