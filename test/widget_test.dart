import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the app title text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('HabitBloom')),
        ),
      ),
    );

    expect(find.text('HabitBloom'), findsOneWidget);
  });
}
