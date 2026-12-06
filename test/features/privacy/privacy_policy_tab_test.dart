import 'package:flutter_test/flutter_test.dart';
import 'package:grammarstudy/app/app_metadata.dart';
import 'package:grammarstudy/features/privacy/presentation/privacy_policy_tab.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The Privacy Policy tab, standalone and embedded in the tab bar.
void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Grammar Study',
      packageName: 'com.stefanronnkvist.paid.grammarstudy',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    resetPrivacyVariablesForTesting();
  });

  tearDown(() {
    resetPrivacyVariablesForTesting();
  });

  testWidgets('standalone tab carries its own scaffold and title', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(
        'developer,app_name,package_name,build_date\n'
        'Stefan Ronnkvist,Grammar Study,com.stefanronnkvist.paid.grammarstudy,01/01/2030\n',
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: PrivacyPolicyTab(
          client: client,
          effectiveDate: '01/01/2030',
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Privacy Policy and Warranty'), findsOneWidget);
    expect(find.textContaining('Developer: Stefan Ronnkvist'), findsNWidgets(2));
    expect(find.textContaining('App Name: $appDisplayName'), findsNWidgets(2));
    expect(find.textContaining('Package Name: $appPackageName'), findsNWidgets(2));
    expect(find.textContaining('Effective Date: 01/01/2030'), findsOneWidget);
    expect(find.textContaining('Build Date: 01/01/2030'), findsOneWidget);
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
