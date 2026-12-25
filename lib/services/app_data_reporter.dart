import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../app/app_metadata.dart';
import 'app_data_web_upload.dart';

/// Endpoint that receives this app's build metadata.
const String appDataEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// Public CSV output that the server rewrites from the [appDataEndpoint] POST.
///
/// It is a static file, not a write endpoint: a POST to this URL returns the
/// current file unchanged. Always write through [appDataEndpoint].
const String appDataCsvEndpoint = 'https://stefanronnkvist.com/appdata.csv';

/// The four camelCase fields the server reads (developer, app name, package
/// name, build date). The CSV is public, so no other data is sent.
Map<String, String> buildCurrentAppDataPayload() {
  return <String, String>{
    'developer': appDeveloper,
    'appName': appDisplayName,
    'packageName': resolveFullPackageName(appPackageName),
    'buildDate': resolveAppDataBuildDate(),
  };
}

/// Returns the full reverse-DNS package id, rejecting placeholders.
String resolveFullPackageName(String candidate) {
  final trimmed = candidate.trim();
  final valid =
      trimmed.isNotEmpty &&
      trimmed.contains('.') &&
      !trimmed.startsWith('com.example.');
  return valid ? trimmed : appPackageName;
}

/// Build date as `YYYY-MM-DD`, overridable with
/// `--dart-define=BUILD_DATE=YYYY-MM-DD`.
String resolveAppDataBuildDate() {
  const override = String.fromEnvironment('BUILD_DATE');
  final parsed = override.isEmpty ? null : DateTime.tryParse(override);
  final date = parsed ?? DateTime.now();
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// Posts the app identity to [appDataEndpoint], which rewrites the app's row
/// in [appDataCsvEndpoint] (`https://stefanronnkvist.com/appdata.csv`).
///
/// Reporting is best-effort: network errors, timeouts, and non-success HTTP
/// responses return `false` and never prevent the app from starting.
Future<bool> postAppData({http.Client? client}) async {
  return _postAppDataPayload(buildCurrentAppDataPayload(), client: client);
}

/// Uploads the current app data so it is stored in
/// [appDataCsvEndpoint] (`https://stefanronnkvist.com/appdata.csv`).
///
/// The CSV file is a static public output; the server only rewrites it when
/// the four camelCase fields are POSTed to [appDataEndpoint]. This function
/// builds those fields from the app metadata, posts them form-urlencoded, and
/// returns whether the upload was sent and accepted (HTTP 2xx).
///
/// On the web the server does not send CORS headers on this endpoint, so the
/// browser's response is opaque. The request still reaches the server and the
/// row is written, so a completed `no-cors` fetch counts as success there.
Future<bool> uploadCurrentAppDataToCsv({http.Client? client}) async {
  if (kIsWeb && client == null) {
    return _uploadAppDataFromWeb(buildCurrentAppDataPayload());
  }
  return _postAppDataPayload(buildCurrentAppDataPayload(), client: client);
}

Future<bool> _postAppDataPayload(
  Map<String, String> payload, {
  http.Client? client,
}) async {
  final bool ownsClient = client == null;
  final http.Client httpClient = client ?? http.Client();
  try {
    final http.Response response = await httpClient
        .post(
          Uri.parse(appDataEndpoint),
          headers: const <String, String>{
            'Accept': 'text/plain, application/json, */*',
          },
          body: payload,
        )
        .timeout(const Duration(seconds: 10));
    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    if (ownsClient) {
      httpClient.close();
    }
  }
}

/// Browser-safe upload for `appdata.php` (no CORS headers on its response).
Future<bool> _uploadAppDataFromWeb(Map<String, String> payload) async {
  try {
    final String body = Uri(queryParameters: payload).query;
    return await postAppDataNoCors(appDataEndpoint, body);
  } catch (_) {
    return false;
  }
}

/// Builds the CSV row the server stores in [appDataCsvEndpoint].
///
/// The columns match the server's `appdata.csv` layout
/// (`developer,app_name,package_name,build_date`).
String buildCurrentAppDataCsvRow() {
  final List<String> fields = <String>[
    appDeveloper,
    appDisplayName,
    resolveFullPackageName(appPackageName),
    resolveAppDataBuildDate(),
  ];
  return '${fields.map(_escapeCsvField).join(',')}\n';
}

/// Returns the CSV header that matches [buildCurrentAppDataCsvRow] field order.
String appDataCsvHeader() => 'developer,app_name,package_name,build_date';

String _escapeCsvField(String value) {
  if (value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
