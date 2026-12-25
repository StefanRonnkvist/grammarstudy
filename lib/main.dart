import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'services/app_data_reporter.dart';

/// Starts Flutter with a bootstrap widget that prepares persistent study data.
///
/// The app also reports its identity (developer, app name, package name and
/// build date) to the developer website once per launch. The report is
/// fire-and-forget: it never blocks startup and failures are ignored.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(postAppData());
  runApp(const AppBootstrap());
}

/// Shows the splash screen while study data loads, then the main application.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  /// Minimum time the splash screen stays visible.
  static const Duration _minimumSplashDuration = Duration(milliseconds: 1800);

  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// Initializes storage while enforcing a minimum splash-screen duration.
  Future<void> _initializeApp() async {
    await Future.wait([
      initializeStudyDatabase(),
      Future<void>.delayed(_minimumSplashDuration),
    ]);

    if (mounted) {
      setState(() => _isReady = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isReady) {
      return const MainApp();
    }

    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
