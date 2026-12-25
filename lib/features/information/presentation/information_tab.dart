import 'package:material_ui/material_ui.dart';

import '../../contact/presentation/contact_page.dart';
import '../../contact/presentation/submissions_csv_page.dart';
import '../../../services/app_data_reporter.dart';

/// Groups the support form and this application's remote submissions.
class InformationTab extends StatefulWidget {
  const InformationTab({super.key, this.onUploadAppData});

  /// Optional override for tests to replace the app-data upload.
  final Future<bool> Function()? onUploadAppData;

  @override
  State<InformationTab> createState() => _InformationTabState();
}

class _InformationTabState extends State<InformationTab>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _uploadingAppData = false;
  String? _uploadMessage;
  bool _uploadIsError = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Uploads the app's identity (developer, app name, package name and build
  /// date) to `appdata.php`, which rewrites this app's row in `appdata.csv`.
  Future<void> _uploadAppData() async {
    if (_uploadingAppData) {
      return;
    }
    setState(() {
      _uploadingAppData = true;
      _uploadMessage = null;
    });
    final bool ok = widget.onUploadAppData != null
        ? await widget.onUploadAppData!()
        : await uploadCurrentAppDataToCsv();
    if (!mounted) {
      return;
    }
    setState(() {
      _uploadingAppData = false;
      _uploadIsError = !ok;
      _uploadMessage = ok
          ? 'App data was uploaded to appdata.csv successfully.'
          : 'Could not upload app data to appdata.csv. Check your connection and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Contact Us'),
            Tab(text: 'Submissions'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // The tab already provides scrolling, so the page must not add
              // its own Scaffold or the nested layout gets an unbounded height.
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: createContactPage(
                  serverUrl: 'https://stefanronnkvist.com/contact.php',
                  wrapInScaffold: false,
                ),
              ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _uploadingAppData ? null : _uploadAppData,
                          icon: _uploadingAppData
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.upload_outlined),
                          label: const Text('Upload App Data'),
                        ),
                        if (_uploadMessage != null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _uploadMessage!,
                              style: TextStyle(
                                color: _uploadIsError
                                    ? colors.error
                                    : colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Expanded(child: SubmissionsCsvCardsView()),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
