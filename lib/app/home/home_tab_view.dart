import 'package:material_ui/material_ui.dart';

import '../../features/features.dart';

/// Renders the content pane for each top-level study area.
class HomeTabView extends StatelessWidget {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        GamesTab(),
        GrammarTab(),
        StructureTab(),
        SentenceTab(),
        HelpTab(),
        InformationTab(),
        // Privacy is an action-only tab: tapping it opens the Privacy Policy
        // web page (handled in HomeScreen's TabBar onTap), so the pane is a
        // blank placeholder and the selected index is restored.
        SizedBox.shrink(),
      ],
    );
  }
}
