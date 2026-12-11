import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:freelancehub/main.dart';

void main() {
  testWidgets('app starts on the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('FreelanceHub'), findsWidgets);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
