import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Browser-safe POST used by [uploadCurrentAppDataToCsv] on the web.
///
/// The endpoint answers without CORS headers, so a normal fetch would fail at
/// the response check. `no-cors` still delivers the form POST; the response is
/// opaque and cannot be read, so a completed fetch is treated as sent.
Future<bool> postAppDataNoCors(String url, String body) async {
  try {
    final web.Request request = web.Request(
      url.toJS,
      web.RequestInit(
        method: 'POST',
        mode: 'no-cors',
        headers:
            <String, String>{
                  'Content-Type': 'application/x-www-form-urlencoded',
                }.jsify()
                as web.HeadersInit,
        body: body.toJS,
      ),
    );
    final web.Response response = await web.window
        .fetch(request)
        .toDart
        .timeout(const Duration(seconds: 10));
    // Opaque response has status 0; any completed fetch counts as sent.
    return response.type == 'opaque' || response.ok;
  } catch (_) {
    return false;
  }
}
