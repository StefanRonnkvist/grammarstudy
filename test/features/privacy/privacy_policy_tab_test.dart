import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grammarstudy/app/app_metadata.dart';
import 'package:grammarstudy/features/privacy/presentation/privacy_policy_tab.dart';

/// The Privacy Policy tab, standalone and embedded in the tab bar.
void main() {
  testWidgets('standalone tab carries its own scaffold and title', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PrivacyPolicyTab(effectiveDate: 'January 1, 2030'),
      ),
    );

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(
      find.textContaining('Privacy Policy and Warranty for $appDisplayName'),
      findsOneWidget,
    );
    expect(find.textContaining('Package: $appPackageName'), findsOneWidget);
    expect(
      find.textContaining('Effective Date: January 1, 2030'),
      findsOneWidget,
    );
    expect(find.text('Information Collection'), findsOneWidget);
    expect(find.text('Data Storage'), findsOneWidget);
    expect(find.text('Third-Party Services'), findsOneWidget);
    expect(find.text('Warranty Disclaimer'), findsOneWidget);
    expect(find.text('1.'), findsOneWidget);
    expect(
      find.text('Package: $appPackageName'),
      findsOneWidget,
      reason: 'the project entry names only this build',
    );
    expect(
      find.textContaining('https://privacy.stefanronnkvist.com/'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('embedded tab drops the duplicate heading and scaffold', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PrivacyPolicyTab(
          usePageScaffold: false,
          showHeading: false,
          effectiveDate: 'January 1, 2030',
        ),
      ),
    );

    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const ValueKey('privacy-policy-panel')), findsOneWidget);
    expect(
      find.textContaining('Privacy Policy and Warranty for'),
      findsNothing,
      reason: 'the surrounding tab already labels the section',
    );
    expect(find.text('Policy Changes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('sections mirror the hosted policy order and name the build', () {
    final sections = PrivacyPolicyTab.sectionsFor(
      appDisplayName,
      appPackageName,
    );
    expect(
      sections.map((section) => section.title).toList(),
      [
        'Information Collection',
        'Data Storage',
        'How Information Is Used',
        'Information Sharing',
        'Third-Party Services',
        'App',
        'Warranty Disclaimer',
        'Policy Changes',
      ],
    );
    expect(
      sections.every((section) => section.body.isNotEmpty),
      isTrue,
    );
    expect(
      sections.firstWhere((section) => section.title == 'App').body,
      'Package: $appPackageName',
    );
  });

  test('the effective date is derived from the build when not overridden', () {
    // The build date is never empty and always carries a year.
    expect(
      resolveBuildDate(),
      matches(RegExp(r'^[A-Z][a-z]+ \d{1,2}, \d{4}$')),
    );
  });

  test('formatBuildDate renders the policy date form', () {
    expect(formatBuildDate(DateTime(2031, 3, 9)), 'March 9, 2031');
  });
}
