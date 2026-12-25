import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grammarstudy/app/app_metadata.dart';
import 'package:grammarstudy/app/home/home_screen.dart';
import 'package:grammarstudy/widgets/privacy_policy_tab.dart';

import '../helpers/test_database.dart';

void main() {
  setUpAll(() async {
    await seedTestDatabase();
  });

  tearDownAll(() async {
    await disposeTestDatabase();
  });

  group('Privacy Policy', () {
    test('policy text carries all sections', () {
      expect(privacyPolicySections.map((s) => s.$1).toList(), [
        'Information Collection',
        'Data Storage',
        'Third-Party Services',
        'Warranty Disclaimer',
        'Policy Changes',
      ]);
    });

    testWidgets('Privacy tab opens the dialog with app metadata', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            themeMode: ThemeMode.system,
            onThemeModeChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Privacy'));
      await tester.pumpAndSettle();

      expect(find.text('Information Collection'), findsOneWidget);
      expect(find.text('Policy Changes'), findsOneWidget);
      expect(find.text('Programmer'), findsOneWidget);
      expect(find.text(appDeveloper), findsOneWidget);
      expect(find.text('Package name'), findsOneWidget);
      expect(find.text(appPackageName), findsOneWidget);
      expect(find.text('Version'), findsOneWidget);
      expect(find.text(appVersion), findsOneWidget);
      expect(find.text('Date updated'), findsOneWidget);
      expect(find.text(resolveBuildDate()), findsOneWidget);

      await tester.tap(find.byTooltip('Close and return to the app'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Close and return to the app'), findsNothing);
    });
  });
}
