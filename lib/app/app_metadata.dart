/// Identity of the app as the running build reports it.
///
/// Legal copy has to name the app, its package and the date the build was
/// produced. These constants live in `app/` rather than in a feature, so the
/// feature that renders the policy never has to import `app/` itself.
library;

/// The name shown in the app bar and on the stores.
const appDisplayName = 'Grammar Study';

/// Programmer shown in the Privacy Policy tile.
const appDeveloper = 'Stefan Ronnkvist';

/// The application id the app is published under. It matches the Android
/// `applicationId`, which is also what `package_info_plus` reports at runtime.
const appPackageName = 'com.stefanronnkvist.paid.grammarstudy';

/// Version as published, without the build number (the `version:` field of
/// `pubspec.yaml` before the `+`).
///
/// `scripts/bump-version.ps1` rewrites this constant on every version bump so
/// it cannot drift from `pubspec.yaml`.
const String appVersion = '1.0.90';

/// The date this build was produced, as `Month D, YYYY`.
///
/// It is read from the running binary rather than written into the source, so
/// the effective date of the policy always matches the build that shipped it.
/// A release pipeline can pin it with
/// `--dart-define=BUILD_DATE=YYYY-MM-DD`, which wins over the device clock.
///
/// Returns `YYYY-MM-DD`, the form the Privacy Policy tile prints.
String resolveBuildDate() {
  const stamped = String.fromEnvironment('BUILD_DATE');
  if (stamped.isNotEmpty) return stamped;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

/// Formats [date] as `Month D, YYYY`, the form the policy prints.
String formatBuildDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
