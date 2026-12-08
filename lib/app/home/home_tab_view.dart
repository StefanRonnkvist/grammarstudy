import 'package:material_ui/material_ui.dart';

import '../../features/features.dart';

/// Renders the content pane for each top-level study area.
class HomeTabView extends StatelessWidget {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabBarView(
      children: [
        GamesTab(),
        GrammarTab(),
        StructureTab(),
        SentenceTab(),
        HelpTab(),
        InformationTab(),
        PrivacyPolicyTab(usePageScaffold: false, showHeading: false),
      ],
    );
  }
}
