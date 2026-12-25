import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:grammarstudy/app/app_metadata.dart';
import 'package:grammarstudy/services/app_data_reporter.dart';

void main() {
  test('buildCurrentAppDataPayload carries the four camelCase fields', () {
    final Map<String, String> payload = buildCurrentAppDataPayload();
    expect(payload.keys.toSet(), <String>{
      'developer',
      'appName',
      'packageName',
      'buildDate',
    });
    expect(payload['developer'], appDeveloper);
    expect(payload['appName'], appDisplayName);
    expect(payload['packageName'], appPackageName);
    expect(payload['buildDate'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });

  test(
    'uploadCurrentAppDataToCsv posts the four fields to appdata.php',
    () async {
      late http.Request captured;
      final MockClient client = MockClient((http.Request request) async {
        captured = request;
        return http.Response('Success: Processed ...', 200);
      });

      final bool ok = await uploadCurrentAppDataToCsv(client: client);

      expect(ok, isTrue);
      expect(captured.method, 'POST');
      expect(
        captured.url.toString(),
        'https://stefanronnkvist.com/appdata.php',
      );
      expect(
        captured.headers['Content-Type'],
        contains('x-www-form-urlencoded'),
      );
      final Map<String, String> body = Uri.splitQueryString(captured.body);
      expect(body.keys.toSet(), <String>{
        'developer',
        'appName',
        'packageName',
        'buildDate',
      });
      expect(body['appName'], appDisplayName);
      expect(body['packageName'], appPackageName);
    },
  );

  test('postAppData sends the same four-field payload', () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response('Success', 200);
    });

    expect(await postAppData(client: client), isTrue);
    expect(captured.url.toString(), appDataEndpoint);
    expect(Uri.splitQueryString(captured.body), buildCurrentAppDataPayload());
  });

  test(
    'buildCurrentAppDataCsvRow matches the published appdata.csv layout',
    () {
      expect(appDataCsvHeader().split(',').toList(), <String>[
        'developer',
        'app_name',
        'package_name',
        'build_date',
      ]);
      final List<String> fields = buildCurrentAppDataCsvRow()
          .trim()
          .split(',')
          .toList();
      expect(fields.length, 4);
      expect(fields[0], appDeveloper);
      expect(fields[1], appDisplayName);
      expect(fields[2], appPackageName);
      expect(fields[3], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    },
  );

  test(
    'upload and post return false on server error and thrown exception',
    () async {
      final MockClient failing = MockClient(
        (_) async => http.Response('nope', 500),
      );
      expect(await uploadCurrentAppDataToCsv(client: failing), isFalse);

      final MockClient throwing = MockClient((_) async {
        throw const SocketException('offline');
      });
      expect(await uploadCurrentAppDataToCsv(client: throwing), isFalse);
      expect(await postAppData(client: throwing), isFalse);
    },
  );

  test('rejects placeholder package names', () {
    expect(resolveFullPackageName('com.example.app'), appPackageName);
    expect(resolveFullPackageName(''), appPackageName);
    expect(resolveFullPackageName(appPackageName), appPackageName);
  });

  test('appdata.php is the write endpoint and appdata.csv its output', () {
    expect(appDataEndpoint, 'https://stefanronnkvist.com/appdata.php');
    expect(appDataCsvEndpoint, 'https://stefanronnkvist.com/appdata.csv');
  });
}
