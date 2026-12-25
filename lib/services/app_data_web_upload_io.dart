/// Non-web fallback: the normal `http.post` path is used on native platforms.
///
/// `no-cors` is a browser-only fetch mode, so native builds never take this
/// route; [postAppDataNoCors] simply reports that it did not send anything.
Future<bool> postAppDataNoCors(String url, String body) async => false;
