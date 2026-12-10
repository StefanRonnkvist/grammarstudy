import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grammarstudy/features/contact/presentation/submissions_csv_page.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const packageInfoChannel = MethodChannel(
    'dev.fluttercommunity.plus/package_info',
  );

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(packageInfoChannel, (call) async {
          switch (call.method) {
            case 'getAll':
            case 'getPackageInfo':
              return {
                'appName': 'Grammar Study',
                'packageName': 'com.stefanronnkvist.paid.grammarstudy',
                'version': '1.0.0',
                'buildNumber': '1',
                'buildSignature': 'test',
              };
            case 'getPackageName':
              return 'com.stefanronnkvist.paid.grammarstudy';
            case 'getPackageVersion':
              return '1.0.0';
            case 'getPackageBuildNumber':
              return '1';
            default:
              return null;
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(packageInfoChannel, null);
  });

  testWidgets('fetches and displays the matching remote submissions', (
    tester,
  ) async {
    final client = MockClient((request) async {
      expect(request.url, Uri.parse('https://example.com/submissions.csv'));
      return http.Response(
        'Name,eMail,App,Version,Series,Content,Date Time\n'
        'Alex,alex@example.com,com.stefanronnkvist.paid.grammarstudy,'
        '1.0,stable,Thanks for the app,2026-12-10',
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubmissionsCsvCardsView(
            csvUrl: 'https://example.com/submissions.csv',
            client: client,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Submission #1'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Thanks for the app'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows retry and retries after a remote request fails', (
    tester,
  ) async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      if (requestCount == 1) {
        return http.Response('Unavailable', 503);
      }
      return http.Response(
        'Name,eMail,App,Version,Series,Content,Date Time\n'
        'Alex,alex@example.com,com.stefanronnkvist.paid.grammarstudy,'
        '1.0,stable,Recovered after retry,2026-12-10',
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubmissionsCsvCardsView(
            csvUrl: 'https://example.com/submissions.csv',
            client: client,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load submissions'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Recovered after retry'),
      ),
      findsOneWidget,
    );
  });
}
