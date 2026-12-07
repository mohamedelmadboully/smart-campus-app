import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus_app/main.dart';

void main() {
  testWidgets(
    'Home and Profile screens render demo data and navigate cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Home screen demo data renders
      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Make today count.'), findsOneWidget);
      expect(find.text('Data Structures'), findsOneWidget);

      // Navigate to Profile via bottom nav bar
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Mohamed Yahia'), findsWidgets);
      expect(find.text('3.68'), findsOneWidget);

      // Open Edit Profile sheet and update name
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Edit profile'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Sara Ahmed',
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Sara Ahmed'), findsWidgets);
      expect(find.text('SA'), findsWidgets);

      // Navigate to Campus Information and verify its route.
      await tester.tap(find.text('Campus'));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
    },
  );

  testWidgets(
    'Home and Profile layouts handle large font scaling without overflow',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.6),
          ),
          child: MyApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
