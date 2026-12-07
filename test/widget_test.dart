import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus_app/main.dart';

void main() {
  testWidgets(
    'Student mode navigates across all 5 tabs and cannot post updates',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Login screen renders first when unauthenticated
      expect(find.text('Smart Campus'), findsOneWidget);
      expect(find.text('Continue in Demo Mode'), findsOneWidget);

      // Enter app as Student via Demo Mode
      await tester.ensureVisible(find.text('Continue in Demo Mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue in Demo Mode'));
      await tester.pumpAndSettle();

      // Home screen renders
      expect(find.text('Make today count.'), findsOneWidget);

      // Navigate to Schedule tab
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Schedule'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Navigate to Updates (Announcements) tab: Student is read-only (no New Update button)
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Updates'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Campus Updates'), findsOneWidget);
      expect(find.text('New Update'), findsNothing);

      // Navigate to Campus Information tab
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Campus'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);

      // Navigate to Profile tab
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mohamed Yahia'), findsWidgets);
      expect(find.text('3.68'), findsOneWidget);

      // Student cannot edit full name or photo after registration (managed by Admin)
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    },
  );

  testWidgets(
    'Admin mode opens dedicated AdminShell with announcements, lock updates, and schedule approvals only',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      final adminButton = find.text('Continue as Demo Admin (admin@alexu.eg)');
      await tester.ensureVisible(adminButton);
      await tester.pumpAndSettle();
      await tester.tap(adminButton);
      await tester.pumpAndSettle();

      // Admin sees Manage Announcements, New Update FAB, and Updates Open toggle
      expect(find.text('Manage Announcements'), findsOneWidget);
      expect(find.text('New Update'), findsOneWidget);
      expect(find.text('Updates Open'), findsOneWidget);

      // Admin does NOT see Student Home or Campus tabs
      expect(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Home'),
        ),
        findsNothing,
      );

      // Admin can close updates, which hides the New Update button
      await tester.tap(find.text('Updates Open'));
      await tester.pumpAndSettle();
      expect(find.text('Updates Closed (Locked)'), findsOneWidget);
      expect(find.text('New Update'), findsNothing);

      // Admin can open Schedule Approvals tab (no student Register classes panel)
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Schedules'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Schedule Approvals'), findsOneWidget);
      expect(find.text('Register classes'), findsNothing);

      // Admin can open Students management tab and search by Student ID
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Students'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Manage Students'), findsOneWidget);

      // Admin can open Admin account tab
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Admin'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Admin Console'), findsOneWidget);
    },
  );

  testWidgets(
    'Login, Home, Updates, and Profile layouts handle large font scaling without overflow',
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

      await tester.ensureVisible(find.text('Continue in Demo Mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue in Demo Mode'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Updates'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
