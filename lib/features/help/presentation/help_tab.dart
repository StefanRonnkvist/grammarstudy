import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/status_views.dart';

/// Presents structured in-app guidance for every study area, game control,
/// preferences, database diagnostics, and privacy principles.
class HelpTab extends StatefulWidget {
  const HelpTab({super.key});

  @override
  State<HelpTab> createState() => _HelpTabState();
}

class _HelpTabState extends State<HelpTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const _sections = <({String title, String body, IconData icon})>[
    (
      title: 'Getting Started',
      icon: Icons.explore_outlined,
      body:
          'Grammar Study organizes grammar learning into seven primary areas: '
          'Games, Grammar, Structure, Sentence, Help, Information, and Privacy Policy.\n\n'
          'A proven study path is:\n'
          '1. Start in Grammar: select a category (such as Noun, Verb, Adjective, or Preposition), '
          'review its linguistic definition, and explore the list of vocabulary values.\n'
          '2. Select any value to view real sentence examples containing that word in context.\n'
          '3. Tap any example in the matches dialog to switch between natural plain text and tagged grammatical structures.\n'
          '4. Reinforce your mastery in Games: test spelling and word types in Slide, vocabulary '
          'in Crossword, and sentence syntax in Drag.\n\n'
          'All study content is bundled locally with the app, ensuring full offline functionality without requiring an active network connection.',
    ),
    (
      title: 'Games Tab',
      icon: Icons.sports_esports_outlined,
      body:
          'The Games tab offers three interactive study modes: Crossword, Slide, and Drag '
          '(the tab opens on Drag by default). Each game includes an on-screen running scoreboard '
          'tracking Correct and Incorrect actions during your active play session. Scores remain '
          'in memory while the game screen is active and reset when the app is restarted.\n\n'
          '• Crossword: Solves dynamically generated 13×13 puzzles built from grammar vocabulary. '
          'Numbered grid cells correspond to Across and Down clues showing direction, answer length, '
          'and grammar category. Tap any numbered cell to focus on that clue; at shared intersections, '
          'choose which clue to solve. Type letters one-by-one. Entered letters stay blue until the entire '
          'clue is filled, then immediately evaluate in green (correct) or red (incorrect). Scoring counts '
          'each entered letter once upon first completion of each clue; re-entries or revealed letters do not '
          'add score. Totals continue across new puzzles while the game screen remains active. Tap an active '
          'cell or clue again to open sentence hints or optionally reveal the word. Hint provides a masked '
          'overview of all words and types. Clear Cell clears editable letters in the active word while '
          'preserving crossings and reveals. New Puzzle generates another unique grid.\n\n'
          '• Slide: Tests word formation and grammar categories. Drag vertical letter columns up or down until '
          'the target letters align with the horizontal highlight row, then tap Submit. Correct positions turn green '
          'and lock in place, while incorrect columns remain movable. The scoreboard increments each correct and incorrect '
          'letter position upon submission. Repeatedly tapping Submit without moving columns does not add duplicate score. '
          'Tap the word type button to read its official definition, tap Hint for an example sentence, or select New Word '
          'for a fresh round.\n\n'
          '• Drag: Reconstructs tagged sentences word-by-word. Target blanks correspond to grammatical parts of speech, '
          'color-coded with distinct palette tones. Drag word chips from the bank into the matching blanks. Correct drops '
          'lock firmly with matching color and increment Correct score; incorrect drops flash red, increment Incorrect score, '
          'and return the word chip to the tray to try again. Dropping outside target areas is ignored. Tap New Sentence '
          'to practice another sentence structure.',
    ),
    (
      title: 'Grammar',
      icon: Icons.menu_book_outlined,
      body:
          'Browse parts of speech and grammatical categories via the horizontal category tabs. '
          'When available, a comprehensive grammatical definition card appears at the top. '
          'The search field filters values in real time as you type, prioritizing words that start with '
          'your query at the top of the list, followed by alphabetical matches.\n\n'
          'Tap any vocabulary value to open its Matches Dialog, showing every example sentence in the study '
          'database containing that word. Each sentence displays in natural readable text; tap it to toggle '
          'the fully annotated grammatical structure with the matched word highlighted. Your last-selected '
          'category is automatically remembered on your device for quick continuation.',
    ),
    (
      title: 'Structure And Sentence',
      icon: Icons.format_list_bulleted_outlined,
      body:
          'The Structure and Sentence tabs provide two complementary perspectives on the study sentence repository:\n\n'
          '• Structure: Displays sentences with explicit parenthesized grammar tags identifying the grammatical role '
          'of every word (e.g. noun, verb, determiner, preposition).\n'
          '• Sentence: Presents the identical sentence collection with all grammar tags stripped away, allowing for '
          'smooth, unobstructed natural reading.\n\n'
          'Both tabs feature instant search-as-you-type with prefix ranking so you can swiftly locate patterns or vocabulary.',
    ),
    (
      title: 'Information: Contact Us And Submissions',
      icon: Icons.info_outline,
      body:
          'The Information tab connects you to support and community submissions:\n\n'
          '• Contact Us: Submit questions, corrections, or suggestions directly to the author. The form automatically '
          'attaches anonymous diagnostic details (package name, version, build number, platform, screen layout, '
          'orientation, and timestamp) to facilitate rapid debugging and resolution.\n'
          '• Submissions: Loads remote project entries and community submissions associated with this app from the server registry, '
          'rendered in a responsive data table on wider screens or stacked cards on mobile displays.\n\n'
          'Both features require an active internet connection; all reference and game features continue to work offline.',
    ),
    (
      title: 'Privacy Policy',
      icon: Icons.policy_outlined,
      body:
          'The Privacy Policy tab outlines the legal terms, warranty disclaimer, app identity, version number, '
          'and directory of projects covered under the policy. Legal text is powered by a hosted single-source '
          'document (http://stefanronnkvist.com/privacy%20text.txt), ensuring all policy updates and terms remain '
          'synchronized across deployments from a single source of truth.\n\n'
          'The app also incorporates bundled offline fallback copies (assets/privacy text.txt and assets/appdata.csv) '
          'so complete policy terms and project registries remain instantly readable even without network access. '
          'Study content, user theme preferences, and saved category selections stay strictly on your local device. '
          'No personal information is collected unless you voluntarily submit a message via Contact Us, and no '
          'third-party analytics or ad trackers are embedded.',
    ),
    (
      title: 'Theme And Preferences',
      icon: Icons.palette_outlined,
      body:
          'Customize your reading experience using the palette icon in the top AppBar. Choose between System theme, '
          'Light theme, or Dark theme. Your selected theme and your last viewed grammar category are saved on your device.\n\n'
          'Game scores, active rounds, and board positions are kept in memory only during play and are reset when the app '
          'is closed. On web platforms, preferences and study data reside in browser local storage and will reset if browser '
          'site data is cleared.',
    ),
    (
      title: 'Database And Troubleshooting',
      icon: Icons.storage_outlined,
      body:
          'Tap the storage icon in the AppBar to inspect the Database Diagnostics dialog. Here you can verify loaded record '
          'counts for grammar types, vocabulary values, tagged sentences, plain sentences, and word definitions.\n\n'
          'If study data ever appears incomplete or needs a reset, tap the Restore button in the diagnostics dialog. '
          'On native platforms, this replaces the active Hive database with the bundled prebuilt snapshot; on web or in '
          'recovery scenarios, it rebuilds seamlessly from the bundled source exports.',
    ),
    (
      title: 'Offline Use And Privacy',
      icon: Icons.wifi_off_outlined,
      body:
          'Grammar Study is engineered from the ground up as an offline-first learning tool. The complete grammar dictionary, '
          'category definitions, thousands of sentence examples, and all three interactive game engines are packaged directly '
          'into the application binary.\n\n'
          'Internet access is used strictly on demand when submitting the Contact Us form, fetching remote Submissions, '
          'or refreshing the hosted single-source privacy text and project registry. When offline, bundled fallback assets '
          '(assets/privacy text.txt and assets/appdata.csv) ensure uninterrupted access. No background analytic beacons '
          'or advertising networks are used.',
    ),
    (
      title: 'Study Tips',
      icon: Icons.lightbulb_outline,
      body:
          'Maximize your learning efficiency with this structured approach:\n'
          '• Explore the Grammar tab to master word categories and definitions.\n'
          '• Compare tagged patterns in Structure against natural examples in Sentence to internalize English syntax rules.\n'
          '• Train recall with Slide to solidify spelling and word classification.\n'
          '• Challenge your vocabulary in Crossword with contextual sentence hints.\n'
          '• Test your sentence construction mastery in Drag by dropping words into grammatical blanks.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final query = _searchQuery.trim().toLowerCase();
    final matchingSections = query.isEmpty
        ? _sections
        : _sections
              .where(
                (s) =>
                    s.title.toLowerCase().contains(query) ||
                    s.body.toLowerCase().contains(query),
              )
              .toList(growable: false);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Help & User Guide', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Comprehensive guidance for navigating study areas, game mechanics, '
              'scoring, settings, data recovery, and offline privacy.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search help topics...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (matchingSections.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: EmptyStateView(
                  message: 'No help topics found matching "$_searchQuery".',
                ),
              ),
            ] else ...[
              for (final section in matchingSections) ...[
                _buildSection(
                  context,
                  title: section.title,
                  icon: section.icon,
                  content: section.body,
                ),
                const SizedBox(height: 14),
              ],
            ],
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.55,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
