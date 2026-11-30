import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:freelancehub/screens/detail_screen.dart';
import 'package:freelancehub/screens/home_screen.dart';

void main() {
  testWidgets('each gig opens details for that gig', (tester) async {
    const gigs = [
      ('Logo Design', 'Ali Khan', 'Design', '25', '4.8'),
      ('Flutter App Development', 'Sara Ahmed', 'Development', '150', '4.9'),
      ('Content Writing', 'Usman Ali', 'Writing', '15', '4.5'),
      ('Video Editing', 'Hina Malik', 'Video Editing', '40', '4.7'),
    ];

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    for (final gig in gigs) {
      final gigTitle = find.text(gig.$1).first;
      await tester.ensureVisible(gigTitle);
      await tester.tap(gigTitle);
      await tester.pumpAndSettle();

      final details = find.byType(DetailScreen);
      expect(
        find.descendant(of: details, matching: find.text(gig.$1)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(gig.$2)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(' ${gig.$3}')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(gig.$4)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(' ${gig.$5}')),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }
  });
}
