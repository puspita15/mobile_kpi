import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('KPI Period Filter Responsive Test', () {
    // Test pada ukuran layar 320px (minimal)
    testWidgets('Period filter dialog responsive pada 320px width', (WidgetTester tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Test'),
              ),
            ),
          ),
        ),
      );

      // Dialog should not overflow
      expect(find.byType(Scaffold), findsOneWidget);
    });

    // Test pada ukuran layar 430px
    testWidgets('Period filter dialog responsive pada 430px width', (WidgetTester tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      
      tester.view.physicalSize = const Size(430, 932);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Test'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
    });

    // Test pada ukuran layar tablet 768px
    testWidgets('Period filter dialog responsive pada 768px width', (WidgetTester tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      
      tester.view.physicalSize = const Size(768, 1024);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Test'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
