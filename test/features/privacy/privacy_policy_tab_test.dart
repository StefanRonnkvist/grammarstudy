import 'dart:convert';
import 'package:flutter/services.dart';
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
        'developer,app_name,package_name,version_number,build_date\n'
        'Stefan Ronnkvist,Grammar Study,com.stefanronnkvist.paid.grammarstudy,1.0.72,01/01/2030\n',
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
    expect(find.textContaining('Version Number: 1.0.72'), findsNWidgets(2));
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
    expect(PrivacyKit.versionNumber, isNotEmpty);
    expect(PrivacyKit.policyTab(), isA<Widget>());
    expect(PrivacyKit.screen(), isA<Widget>());
  });

  test('PrivacyKit captures version number from package info', () async {
    await PrivacyKit.captureBootVariables();
    expect(PrivacyKit.versionNumber, '1.0.0');

    PrivacyKit.versionNumber = '2.3.4';
    expect(PrivacyKit.versionNumber, '2.3.4');
    expect(PrivacyKit.appVersion, '2.3.4');
  });

  test('postAppData includes versionNumber and other variables in payload', () async {
    Map<String, String>? sentPayload;
    final client = MockClient((request) async {
      sentPayload = request.bodyFields;
      return http.Response('OK', 200);
    });

    PrivacyKit.versionNumber = '1.2.3';
    final success = await PrivacyKit.reportAppData(client: client);

    expect(success, isTrue);
    expect(sentPayload, isNotNull);
    expect(sentPayload!['developer'], PrivacyKit.appDeveloper);
    expect(sentPayload!['appName'], PrivacyKit.appDisplayName);
    expect(sentPayload!['packageName'], PrivacyKit.appPackageName);
    expect(sentPayload!['buildDate'], PrivacyKit.privacyPolicyEffectiveDate);
    expect(sentPayload!['VERSION_NUMBER'], '1.2.3');
    expect(sentPayload!['versionNumber'], '1.2.3');
    expect(sentPayload!['version'], '1.2.3');
  });

  test('parseProjectsCsv extracts all values from appdata.csv format', () {
    const csv = 'developer,app_name,package_name,version_number,build_date\n'
        '"Stefan Ronnkvist","Grammar Study",com.stefanronnkvist.paid.grammarstudy,1.0.72,12/06/2026\n';
    final projects = parseProjectsCsv(utf8.encode(csv));

    expect(projects, hasLength(1));
    final p = projects.first;
    expect(p.developer, 'Stefan Ronnkvist');
    expect(p.appName, 'Grammar Study');
    expect(p.packageName, 'com.stefanronnkvist.paid.grammarstudy');
    expect(p.versionNumber, '1.0.72');
    expect(p.buildDate, '12/06/2026');

    final labels = p.fields.map((f) => f.label).toList();
    final values = p.fields.map((f) => f.value).toList();
    expect(labels, [
      'Developer',
      'App Name',
      'Package Name',
      'Version Number',
      'Build Date',
    ]);
    expect(values, [
      'Stefan Ronnkvist',
      'Grammar Study',
      'com.stefanronnkvist.paid.grammarstudy',
      '1.0.72',
      '12/06/2026',
    ]);
  });

  test('fetchCurrentAppData returns matching entry from appdata.csv', () async {
    final client = MockClient((request) async {
      return http.Response(
        'developer,app_name,package_name,version_number,build_date\n'
        '"Stefan Ronnkvist","Other App",com.example.other,2.0.0,01/01/2025\n'
        '"Stefan Ronnkvist","Grammar Study",com.stefanronnkvist.paid.grammarstudy,1.0.72,12/06/2026\n',
        200,
      );
    });

    final current = await fetchCurrentAppData(client: client);
    expect(current.appName, 'Grammar Study');
    expect(current.packageName, 'com.stefanronnkvist.paid.grammarstudy');
    expect(current.versionNumber, '1.0.72');
    expect(current.buildDate, '12/06/2026');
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

  test('fetchProjects falls back to bundled asset when remote request fails', () async {
    const csvContent = '''developer,app_name,package_name,build_date
"Stefan Ronnkvist","Grammar Study",com.stefanronnkvist.paid.grammarstudy,12/07/2026
''';
    final mockBundle = _TestAssetBundle({
      projectsCsvAssetPath: csvContent,
    });

    final mockClient = MockClient((request) async {
      throw Exception('CORS or Network error');
    });

    final projects = await fetchProjects(
      client: mockClient,
      bundle: mockBundle,
    );

    expect(projects, isNotEmpty);
    expect(projects.first.appName, equals('Grammar Study'));
    expect(projects.first.packageName, equals('com.stefanronnkvist.paid.grammarstudy'));
  });

  test('resolvePrivacyTextUri normalizes URLs with spaces and shorthand', () {
    expect(
      resolvePrivacyTextUri('http://stefanronnkvist privacy text.txt').toString(),
      'https://stefanronnkvist.com/privacy%20text.txt',
    );
    expect(
      resolvePrivacyTextUri('http://stefanronnkvist').toString(),
      'https://stefanronnkvist.com/privacy%20text.txt',
    );
    expect(
      resolvePrivacyTextUri('http://stefanronnkvist.com/privacy text.txt').toString(),
      'http://stefanronnkvist.com/privacy%20text.txt',
    );
    expect(
      resolvePrivacyTextUri('https://stefanronnkvist.com/privacy%20text.txt').toString(),
      'https://stefanronnkvist.com/privacy%20text.txt',
    );
  });

  test('parsePrivacyText extracts title, projects, and sections from single source text', () {
    const raw = '''\uFEFF<title>Custom Privacy and Warranty</title>
<title>Projects</title><description>
Custom projects text for single source changes</description> 
<title>First Custom Section</title><description>
Description of the first section.</description>
<title>Second Custom Section</title><description>
Description of the second section.</description>''';

    final doc = parsePrivacyText(raw);
    expect(doc.title, 'Custom Privacy and Warranty');
    expect(doc.projectsTitle, 'Projects');
    expect(doc.projectsDescription, 'Custom projects text for single source changes');
    expect(doc.sections, hasLength(2));
    expect(doc.sections[0].title, 'First Custom Section');
    expect(doc.sections[0].description, 'Description of the first section.');
    expect(doc.sections[1].title, 'Second Custom Section');
    expect(doc.sections[1].description, 'Description of the second section.');
  });

  test('parsePrivacyText falls back to defaults on malformed input', () {
    final doc = parsePrivacyText('no tags here');
    expect(doc.title, defaultPrivacyPolicyTitle);
    expect(doc.projectsTitle, defaultProjectsTitle);
    expect(doc.sections, equals(privacyPolicySections));
  });

  test('fetchPrivacyText fetches remote text from single source endpoint', () async {
    const remoteContent = '''<title>Remote Policy Title</title>
<title>Projects</title><description>Remote projects description</description>
<title>Remote Section</title><description>Remote section body text.</description>''';

    final client = MockClient((request) async {
      return http.Response(remoteContent, 200);
    });

    final doc = await fetchPrivacyText(client: client);
    expect(doc.title, 'Remote Policy Title');
    expect(doc.projectsDescription, 'Remote projects description');
    expect(doc.sections, hasLength(1));
    expect(doc.sections.first.title, 'Remote Section');
    expect(doc.sections.first.description, 'Remote section body text.');
  });

  test('fetchPrivacyText falls back to bundled asset when remote fails', () async {
    const bundledContent = '''<title>Bundled Policy Title</title>
<title>Projects</title><description>Bundled projects description</description>
<title>Bundled Section</title><description>Bundled section body text.</description>''';

    final mockBundle = _TestAssetBundle({
      privacyTextAssetPath: bundledContent,
    });

    final client = MockClient((request) async {
      throw Exception('Network error');
    });

    final doc = await fetchPrivacyText(client: client, bundle: mockBundle);
    expect(doc.title, 'Bundled Policy Title');
    expect(doc.projectsDescription, 'Bundled projects description');
    expect(doc.sections.first.title, 'Bundled Section');
  });

  test('PrivacyKit exposes single source privacy text configuration', () {
    expect(PrivacyKit.privacyTextUrl, defaultPrivacyTextUrl);
    PrivacyKit.privacyTextUrl = 'http://stefanronnkvist.com/privacy%20text.txt';
    expect(PrivacyKit.privacyTextUrl, 'http://stefanronnkvist.com/privacy%20text.txt');
    expect(PrivacyKit.defaultDocument.title, defaultPrivacyPolicyTitle);
  });

  testWidgets('PrivacyPolicyTab renders single-source remote privacy text', (
    tester,
  ) async {
    const remotePolicy = '''<title>Single Source Policy Title</title>
<title>Projects</title><description>Single source projects description</description>
<title>Single Source Section</title><description>Single source content body.</description>''';

    final client = MockClient((request) async {
      if (request.url.path.endsWith('.csv')) {
        return http.Response(
          'developer,app_name,package_name,version_number,build_date\n'
          'Stefan Ronnkvist,Grammar Study,com.stefanronnkvist.paid.grammarstudy,1.0.72,01/01/2030\n',
          200,
        );
      }
      return http.Response(remotePolicy, 200);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: PrivacyPolicyTab(
          client: client,
          effectiveDate: '01/01/2030',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Single Source Policy Title'), findsOneWidget);
    expect(find.text('Single source projects description'), findsOneWidget);
    expect(find.text('Single Source Section'), findsOneWidget);
    expect(find.text('Single source content body.'), findsOneWidget);
  });
}

class _TestAssetBundle extends CachingAssetBundle {
  _TestAssetBundle(this._assets);

  final Map<String, String> _assets;

  @override
  Future<ByteData> load(String key) async {
    final content = _assets[key];
    if (content != null) {
      final bytes = Uint8List.fromList(utf8.encode(content));
      return ByteData.sublistView(bytes);
    }
    throw Exception('Asset not found: $key');
  }
}
