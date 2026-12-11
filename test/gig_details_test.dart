import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:freelancehub/screens/auth_screen.dart';
import 'package:freelancehub/screens/detail_screen.dart';
import 'package:freelancehub/screens/home_screen.dart';

void main() {
  testWidgets('profile displays the logged-in user details', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'profile.user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    final loginButton = find.widgetWithText(ElevatedButton, 'Login').last;
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('profile.user'), findsOneWidget);
    expect(find.text('profile.user@example.com'), findsOneWidget);
    expect(find.text('Popular Gigs'), findsNothing);
  });

  testWidgets('posting a gig adds it to the gig list', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.tap(find.byTooltip('Post a Gig').first);
    await tester.pumpAndSettle();
    expect(find.text('Choose Image'), findsOneWidget);
    expect(find.text('No image selected (optional)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Gig Title'),
      'Test Gig',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Seller Name'),
      'Test Seller',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Category'),
      'Testing',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price (\$)'),
      '50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Delivery Days'),
      '7',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'A valid test gig description',
    );

    await tester.ensureVisible(find.text('Post Gig'));
    await tester.tap(find.text('Post Gig'));
    await tester.pumpAndSettle();

    expect(find.text('Test Gig'), findsOneWidget);
    expect(find.text('Test Seller'), findsOneWidget);
    expect(find.byIcon(Icons.work_outline), findsOneWidget);
  });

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
