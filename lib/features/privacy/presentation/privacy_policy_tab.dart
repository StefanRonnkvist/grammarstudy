import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../privacy_kit.dart';

export '../privacy_kit.dart' hide appDisplayName, appPackageName;

/// The privacy tab for the application, presenting [PrivacyKit]'s policy
/// document, current app identity, and hosted project registry.
class PrivacyPolicyTab extends StatelessWidget {
  const PrivacyPolicyTab({
    super.key,
    this.usePageScaffold = true,
    this.showHeading = true,
    this.effectiveDate,
    this.appName,
    this.packageName,
    this.versionNumber,
    this.client,
    this.bundle,
  });

  /// When false, the caller already provides a Scaffold (e.g. inside a TabBarView),
  /// so only the scrollable policy body is built.
  final bool usePageScaffold;

  /// Retained for backwards compatibility with callers.
  final bool showHeading;

  /// Overrides the effective date displayed on the policy.
  final String? effectiveDate;

  /// Name the policy is printed for.
  final String? appName;

  /// Package name the policy is printed for.
  final String? packageName;

  /// Version number the policy is printed for.
  final String? versionNumber;

  /// Optional HTTP client for tests or custom transport.
  final http.Client? client;

  /// Optional asset bundle for tests or custom asset loading.
  final AssetBundle? bundle;

  /// The policy sections from [PrivacyKit].
  static List<PrivacySection> sectionsFor([
    String? appName,
    String? packageName,
  ]) => privacyPolicySections;

  @override
  Widget build(BuildContext context) {
    if (appName != null && appName!.isNotEmpty) {
      PrivacyKit.appDisplayName = appName!;
    }
    if (packageName != null && packageName!.isNotEmpty) {
      PrivacyKit.appPackageName = packageName!;
    }
    if (versionNumber != null && versionNumber!.isNotEmpty) {
      PrivacyKit.versionNumber = versionNumber!;
    }
    if (effectiveDate != null && effectiveDate!.isNotEmpty) {
      PrivacyKit.privacyPolicyEffectiveDate = effectiveDate!;
    }

    final body = PrivacyTab(client: client, bundle: bundle);

    if (!usePageScaffold) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(child: body),
    );
  }
}
