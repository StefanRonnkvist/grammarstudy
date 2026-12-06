import 'package:flutter_test/flutter_test.dart';
import 'package:grammarstudy/app/app_metadata.dart';
import 'package:grammarstudy/features/privacy/presentation/privacy_policy_tab.dart';
import 'package:material_ui/material_ui.dart';

/// The Privacy Policy tab, standalone and embedded in the tab bar.
void main() {
  setUp(() {
    resetPrivacyVariablesForTesting();
  });

  tearDown(() {
    resetPrivacyVariablesForTesting();
  });

  testWidgets('standalone tab carries its own scaffold and title', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPolicyTab(effectiveDate: '01/01/2030')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Privacy Policy and Warranty'), findsOneWidget);
    expect(find.textContaining('Developer: Stefan Ronnkvist'), findsOneWidget);
    expect(find.textContaining('App Name: $appDisplayName'), findsOneWidget);
    expect(find.textContaining('Package Name: $appPackageName'), findsOneWidget);
    expect(find.textContaining('Effective Date: 01/01/2030'), findsOneWidget);
    expect(find.text('Information Collection'), findsOneWidget);
    expect(find.text('Data Storage'), findsOneWidget);
    expect(find.text('How Information Is Used'), findsOneWidget);
    expect(find.text('Information Sharing'), findsOneWidget);
    expect(find.text('Third-Party Services'), findsOneWidget);
    expect(find.text('Warranty Disclaimer'), findsOneWidget);
    expect(find.text('Policy Changes'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('embedded tab drops scaffold and provides scrollable panel', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PrivacyPolicyTab(
          usePageScaffold: false,
          showHeading: false,
          effectiveDate: '01/01/2030',
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const ValueKey('privacy-policy-panel')), findsOneWidget);
    expect(find.text('Privacy Policy and Warranty'), findsOneWidget);
    expect(find.text('Policy Changes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('sections mirror the hosted policy order', () {
    final sections = privacyPolicySections;
    expect(sections.map((section) => section.title).toList(), [
      'Information Collection',
      'Data Storage',
      'How Information Is Used',
      'Information Sharing',
      'Third-Party Services',
      'Warranty Disclaimer',
      'Policy Changes',
    ]);
    expect(sections.every((section) => section.description.isNotEmpty), isTrue);
  });

  test('PrivacyKit provides app identity and entry points', () {
    expect(PrivacyKit.appDeveloper, 'Stefan Ronnkvist');
    expect(PrivacyKit.appDisplayName, appDisplayName);
    expect(PrivacyKit.appPackageName, appPackageName);
    expect(PrivacyKit.policyTab(), isA<Widget>());
    expect(PrivacyKit.screen(), isA<Widget>());
  });

  test('the effective date is derived from the build when not overridden', () {
    expect(
      resolveBuildDate(),
      matches(RegExp(r'^[A-Z][a-z]+ \d{1,2}, \d{4}$')),
    );
  });

  test('formatBuildDate renders the policy date form', () {
    expect(formatBuildDate(DateTime(2031, 3, 9)), 'March 9, 2031');
  });
}
