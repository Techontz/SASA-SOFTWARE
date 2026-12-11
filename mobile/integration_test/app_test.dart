// End-to-end run against a real SASA API, signed in as a seeded test account.
//
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_test.dart \
//     --dart-define=SASA_API_URL=http://127.0.0.1:8020/api/v1 \
//     --dart-define=SASA_TEST_EMAIL=field@sasa.test --dart-define=SASA_TEST_PASSWORD=password
//
// It signs in, walks every tab, opens records, checks a form's validation,
// logs a real grievance and screenshots each screen into build/screens/.
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sasa/main.dart' as app;
import 'package:sasa/widgets/records.dart';
import 'package:sasa/widgets/ui.dart';

const email = String.fromEnvironment('SASA_TEST_EMAIL', defaultValue: 'field@sasa.test');
const password = String.fromEnvironment('SASA_TEST_PASSWORD', defaultValue: 'password');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps frames until the finder matches. The app has looping skeleton
  /// animations, so pumpAndSettle would never return.
  Future<void> waitFor(WidgetTester tester, Finder finder, {int seconds = 20}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await tester.pump();
      if (finder.evaluate().isNotEmpty) return;
    }
    await binding.takeScreenshot('zz-timeout');
    throw TestFailure('Timed out waiting for $finder');
  }

  Future<void> settle(WidgetTester tester, [int ms = 1200]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
  }

  var shots = 0;
  Future<void> shot(WidgetTester tester, String name) async {
    await settle(tester, 900);
    shots++;
    await binding.takeScreenshot('${shots.toString().padLeft(2, '0')}-$name');
  }

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await settle(tester, 600);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byWidgetPredicate((w) => w is Tap && w.semanticLabel == 'Back').first);
    await settle(tester, 700);
  }

  testWidgets('a field officer uses SASA end to end', (tester) async {
    await const FlutterSecureStorage().deleteAll();
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
    app.main();

    // Sign in.
    await waitFor(tester, find.text('Sign in'));
    await shot(tester, 'sign-in');
    await tester.enterText(find.byType(CupertinoTextField).at(0), email);
    await tester.enterText(find.byType(CupertinoTextField).at(1), 'wrong-password');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await waitFor(tester, find.textContaining('do not match'));
    await tester.tap(find.byType(CupertinoTextField).at(1));
    await tester.pump();
    await tester.enterText(find.byType(CupertinoTextField).at(1), password);
    await tester.ensureVisible(find.text('Sign in'));
    await tester.pump();
    await tester.tap(find.text('Sign in'));

    // Today.
    await waitFor(tester, find.text('Needs attention'));
    await waitFor(tester, find.byType(CasePoster));
    await shot(tester, 'today');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -700));
    await shot(tester, 'today-shelves');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
    await shot(tester, 'today-bottom');

    // Grievances.
    await tab(tester, 'Grievances');
    await waitFor(tester, find.byType(GrievanceTile));
    await shot(tester, 'grievances');
    await tester.tap(find.text('Overdue').first);
    await settle(tester, 1500);
    await shot(tester, 'grievances-overdue');
    await tester.tap(find.text('All').first);
    await waitFor(tester, find.byType(GrievanceTile));
    await tester.tap(find.byType(GrievanceTile).first);
    await waitFor(tester, find.text('Their account'));
    await shot(tester, 'grievance');
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -600));
    await shot(tester, 'grievance-more');
    await back(tester);

    // Stakeholders.
    await tab(tester, 'Stakeholders');
    await waitFor(tester, find.byType(StakeholderTile));
    await shot(tester, 'stakeholders');
    await tester.tap(find.byType(StakeholderTile).first);
    await waitFor(tester, find.text('Contact'));
    await shot(tester, 'stakeholder');
    await back(tester);

    // Engagements.
    await tab(tester, 'Engagements');
    await waitFor(tester, find.byType(EngagementTile));
    await shot(tester, 'engagements');
    await tester.tap(find.byType(EngagementTile).first);
    await waitFor(tester, find.text('Details'));
    await shot(tester, 'engagement');
    await back(tester);

    // Log a grievance: first the validation, then a real save.
    await tab(tester, 'Today');
    await tester.scrollUntilVisible(find.text('Log a\ngrievance'), -300, scrollable: find.byType(Scrollable).first);
    await settle(tester);
    await tester.tap(find.text('Log a\ngrievance'));
    await waitFor(tester, find.text('Save to SASA'));
    await shot(tester, 'new-grievance');
    await tester.tap(find.text('Save to SASA'));
    await waitFor(tester, find.textContaining('need attention'));
    await shot(tester, 'new-grievance-errors');

    await tester.tap(find.text('Anonymous'));
    await settle(tester, 400);

    // Required fields carry a " *" after their label.
    Finder labelled(String label) => find.textContaining(RegExp('^${RegExp.escape(label)}( \\*)?\$'));

    // Bring a field to the middle of the form, clear of the Save bar.
    Future<void> reveal(Finder finder) async {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.4);
      await settle(tester, 300);
    }

    Future<void> pick(String label, {String? option}) async {
      await reveal(labelled(label).first);
      await tester.tap(labelled(label).first);
      await settle(tester, 900);
      // The picker is the last bottom sheet; the form's Save bar is the first.
      final sheet = find.byType(BottomSheet).last;
      if (option != null) {
        await tester.tap(find.descendant(of: sheet, matching: find.text(option)).first);
      } else {
        // The first choice in the list (index 0 is the sheet's close button).
        await tester.tap(find.descendant(of: sheet, matching: find.byType(Tap)).at(1));
      }
      await settle(tester, 700);
    }

    Future<void> type(String label, String text) async {
      final field = find.ancestor(of: labelled(label).first, matching: find.byType(Column)).first;
      final input = find.descendant(of: field, matching: find.byType(CupertinoTextField)).first;
      await reveal(input);
      await tester.enterText(input, text);
      await tester.pump();
    }

    await pick('Language used', option: 'Kiswahili');
    await pick('Gender', option: 'Female');
    await type('Summary', 'Dust from haulage trucks near the school');
    await type('Their account', 'Trucks pass every few minutes from early morning and the dust settles on the houses and the classrooms.');
    await type('What they want done', 'Water the road twice a day.');
    await pick('Place');
    await type('Describe it', 'By the primary school gate');
    await tester.tap(find.text('Save to SASA'));
    await waitFor(tester, find.textContaining('opened'), seconds: 30);
    await shot(tester, 'grievance-saved');
    await tester.tap(find.text('View case'));
    await waitFor(tester, find.text('Anonymous case'));
    await shot(tester, 'grievance-new-case');
    await back(tester);

    // Account and light mode.
    await tab(tester, 'Account');
    await waitFor(tester, find.text('Sign out'));
    await shot(tester, 'account');
    await reveal(find.text('Light'));
    await tester.tap(find.text('Light'));
    await settle(tester, 800);
    await shot(tester, 'account-light');
    await tab(tester, 'Today');
    await shot(tester, 'today-light');
    await tab(tester, 'Grievances');
    await shot(tester, 'grievances-light');
    await tab(tester, 'Account');
    await reveal(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await settle(tester, 600);
  });
}
