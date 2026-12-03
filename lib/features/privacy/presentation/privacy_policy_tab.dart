import 'package:material_ui/material_ui.dart';

import '../../../app/app_metadata.dart';

/// One titled section of the policy.
class PrivacySection {
  const PrivacySection({required this.title, required this.body});

  final String title;
  final String body;
}

/// Legal tab showing the privacy policy published for the app family at
/// https://privacy.stefanronnkvist.com/, specialized to this app.
///
/// The section order, headings and wording follow the hosted policy; only the
/// wording that named "the website" is restated for the app, and the project
/// list of the hosted page is replaced by the single entry for this build.
class PrivacyPolicyTab extends StatelessWidget {
  const PrivacyPolicyTab({
    super.key,
    this.usePageScaffold = true,
    this.showHeading = true,
    this.effectiveDate,
    this.appName = appDisplayName,
    this.packageName = appPackageName,
  });

  /// When false, the caller already provides a Scaffold (e.g. a pushed
  /// full-screen dialog page), so only the scrollable policy body is built.
  final bool usePageScaffold;

  /// When false, the leading title is omitted because the surrounding tab
  /// already labels the section (avoids a duplicated heading).
  final bool showHeading;

  /// Overrides the effective date. When null it is derived from the running
  /// build, so it always matches the date the binary was produced.
  final String? effectiveDate;

  /// Name and package the policy is printed for. They default to the values
  /// that are compiled into this build.
  final String appName;
  final String packageName;

  /// The policy sections, in the order the hosted policy presents them.
  static List<PrivacySection> sectionsFor(String appName, String packageName) =>
      [
        const PrivacySection(
          title: 'Information Collection',
          body:
              'This app may collect information that you provide directly, '
              'such as your name, email address, and the contents of messages '
              'you send through the Contact Us form.',
        ),
        const PrivacySection(
          title: 'Data Storage',
          body:
              'Study content, the theme you choose, the Grammar category last '
              'opened, and game progress are stored locally on your device. '
              'Nothing you study or choose is uploaded to a server or any '
              'cloud service.',
        ),
        PrivacySection(
          title: 'How Information Is Used',
          body:
              'Information you provide is used to respond to inquiries, '
              'maintain $appName, and improve its content and functionality.',
        ),
        const PrivacySection(
          title: 'Information Sharing',
          body:
              'Personal information is not sold or rented. It may be disclosed '
              'when required by law or when necessary to protect the app and '
              'its users.',
        ),
        const PrivacySection(
          title: 'Third-Party Services',
          body:
              'The app includes no advertising or analytics services. The only '
              'third-party service involved is the contact service that '
              'delivers a message you send through Contact Us, and it receives '
              'nothing unless you submit that form.',
        ),
        PrivacySection(title: 'App', body: 'Package: $packageName'),
        PrivacySection(
          title: 'Warranty Disclaimer',
          body:
              '$appName and its content are provided as is, without warranties '
              'of any kind. Availability, accuracy, and fitness for a '
              'particular purpose are not guaranteed.',
        ),
        const PrivacySection(
          title: 'Policy Changes',
          body:
              'This policy may be updated periodically. Any changes will be '
              'shown in this tab with a revised effective date.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark
        ? const Color(0xFFE6E1E5)
        : const Color(0xFF1C1B1F);
    final bodyColor = isDark
        ? const Color(0xFFCAC4D0)
        : const Color(0xFF49454F);
    final metaColor = isDark
        ? const Color(0xFF938F99)
        : const Color(0xFF79747E);
    final effectiveDate = this.effectiveDate ?? resolveBuildDate();
    final sections = sectionsFor(appName, packageName);

    final body = SingleChildScrollView(
      key: const ValueKey('privacy-policy-panel'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeading) ...[
            Text(
              'Privacy Policy and Warranty for $appName',
              style: theme.textTheme.titleLarge?.copyWith(
                color: headingColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            'Effective Date: $effectiveDate',
            style: theme.textTheme.bodyMedium?.copyWith(color: metaColor),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < sections.length; i++) ...[
            _SectionRow(
              number: i + 1,
              section: sections[i],
              theme: theme,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            if (i != sections.length - 1) const Divider(height: 24),
          ],
          const SizedBox(height: 24),
          Text(
            'Source: https://privacy.stefanronnkvist.com/',
            style: theme.textTheme.bodySmall?.copyWith(color: metaColor),
          ),
        ],
      ),
    );

    // The caller supplies the chrome (AppBar/tab bar) when embedded; only the
    // standalone route needs its own Scaffold.
    if (!usePageScaffold) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: body,
    );
  }
}

/// Renders one numbered policy heading and its explanatory text.
class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.number,
    required this.section,
    required this.theme,
    required this.headingColor,
    required this.bodyColor,
  });

  final int number;
  final PrivacySection section;
  final ThemeData theme;
  final Color headingColor;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    final headingStyle = theme.textTheme.titleMedium?.copyWith(
      color: headingColor,
      fontWeight: FontWeight.w600,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 28, child: Text('$number.', style: headingStyle)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(section.title, style: headingStyle),
              const SizedBox(height: 4),
              Text(
                section.body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: bodyColor,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
