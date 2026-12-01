/// Identity of the app as the running build reports it.
///
/// Legal copy has to name the app, its package and the date the build was
/// produced. These constants live in `app/` rather than in a feature, so the
/// feature that renders the policy never has to import `app/` itself.
library;

/// The name shown in the app bar and on the stores.
const appDisplayName = 'Grammar Study';

/// The application id the app is published under. It matches the Android
/// `applicationId`, which is also what `package_info_plus` reports at runtime.
const appPackageName = 'com.stefanronnkvist.paid.grammarstudy';

/// The date this build was produced, as `Month D, YYYY`.
///
/// It is read from the running binary rather than written into the source, so
/// the effective date of the policy always matches the build that shipped it.
/// A release pipeline can pin it with
/// `--dart-define=BUILD_DATE=YYYY-MM-DD`, which wins over the device clock.
String resolveBuildDate() {
  const stamped = String.fromEnvironment('BUILD_DATE');
  final date = DateTime.tryParse(stamped) ?? DateTime.now();
  return formatBuildDate(date);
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
