import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/status_views.dart';

/// Presents structured in-app guidance for every study area, game control,
/// preferences, database diagnostics, and offline use.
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
          'Grammar Study organizes grammar learning into six primary areas: '
          'Games, Grammar, Structure, Sentence, Help, and Information, plus a '
          'Privacy tab that displays the Privacy Policy inside the app.\n\n'
          'A proven study path is:\n'
          '1. Start in Grammar: select a category (such as Noun, Verb, Adjective, or Preposition), '
          'review its linguistic definition, and explore the list of vocabulary values.\n'
          '2. Select any value to view real sentence examples containing that word in context.\n'
          '3. Tap any example in the matches dialog to switch between natural plain text and tagged grammatical structures.\n'
          '4. Reinforce your mastery in Games: test spelling and word types in Slide, vocabulary '
          'in Crossword, and sentence syntax in Drag.\n\n'
          'The bundled study database holds 12 grammar categories with about 5,500 vocabulary values, a definition for each '
          'category, and about 5,800 example sentences in both tagged and plain form. All of it is packaged locally with '
          'the app, ensuring full offline functionality without requiring an active network connection.',
    ),
    (
      title: 'Games Tab',
      icon: Icons.sports_esports_outlined,
      body:
          'The Games tab offers three interactive study modes: Crossword, Slide, and Drag '
          '(the tab opens on Drag by default). Each game includes an on-screen running scoreboard '
          'tracking Correct and Incorrect actions during your active play session. Scores remain '
          'in memory while the game screen stays alive and reset when the app is restarted.\n\n'
          '• Crossword: Solves dynamically generated 13×13 puzzles built from grammar vocabulary. '
          'Numbered grid cells correspond to Across and Down clues showing direction, answer length, '
          'and grammar type. Tap a cell to select its word; tapping the same cell again opens the '
          'sentence hint for that word. At shared intersections, choose which clue to solve. '
          'Type the letters in the input field below the grid. Entered letters stay blue until the entire '
          'clue is filled, then evaluate in green (correct) or red (incorrect). Scoring counts '
          'each entered letter once upon first completion of each clue; re-entries or revealed letters do not '
          'add score. Totals continue across new puzzles while the game screen remains active. '
          'Tap a clue in the list to view its word type and sentence hint, with the option to reveal the word. '
          'The Hint button opens a masked overview of every word in the puzzle with its type. '
          'Clear Cell clears editable letters in the active word while preserving crossings and reveals. '
          'New Puzzle generates another unique grid.\n\n'
          '• Slide: Tests word formation and grammar categories. Drag vertical letter columns up or down until '
          'the target letters align with the horizontal highlight row, then tap Submit. Correct positions turn green '
          'and lock in place, and incorrect columns remain movable. The scoreboard increments each correct and incorrect '
          'letter position upon submission; moving any column resets that submission and tapping Submit again rescores '
          'the current positions. Tap the word type label to read its official definition, tap Hint for a sentence '
          'containing the answer, or select New Word for a fresh round.\n\n'
          '• Drag: Reconstructs tagged sentences word-by-word. Target blanks correspond to grammatical parts of speech, '
          'color-coded with distinct palette tones. Drag word chips from the word list into the matching blanks. Correct drops '
          'fix firmly with matching color and increment Correct score; incorrect drops briefly flash the unmatched targets red, '
          'increment Incorrect score, and leave the word chip in the list to try again. Dropping outside target areas is ignored. '
          'Tap New Sentence to practice another sentence structure.'
    ),
    (
      title: 'Grammar',
      icon: Icons.menu_book_outlined,
      body:
          'Browse parts of speech and grammatical categories via the horizontal category tabs. '
          'A definition card for the active category appears at the top of the list. '
          'The search field filters values in real time as you type, prioritizing words that start with '
          'your query at the top of the list, followed by alphabetical matches.\n\n'
          'Tap any vocabulary value to open its Matches Dialog, showing every example sentence in the study '
          'database that contains that word. Each sentence displays in natural readable text; tap it to toggle '
          'the fully annotated grammatical structure with the matched word highlighted. Your last-selected '
          'category is automatically remembered on your device for quick continuation.'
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
          '• Contact Us: Submit questions, corrections, or suggestions directly to the author. The form validates your '
          'name (at least 2 characters), a valid return email address, and your question (at least 5 characters). When '
          'you send the form, it includes the name and email you provide plus app diagnostics (package name, app version, '
          'build number, AAB/MSIX artifact version, platform, screen layout, orientation, and UTC timestamp) to help '
          'investigate the request. A successful send clears only the question field so your contact details stay '
          'available for another message. The request has a 20-second timeout.\n'
          '• Submissions: Fetches the latest remote CSV and shows entries whose App column matches this app, as cards '
          'with App, Version, Series, Content, and Date Time. If the request fails, check your connection and use Retry '
          'to load it again.\n'
          '• Upload App Data: Sends this app\'s identity (developer, app name, package name, and build date) to the '
          'developer website so the published app list stays current. A message under the button reports the result.\n\n'
          'These features require an active internet connection; all reference and game features continue to work offline.',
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
          'Tap the storage icon in the AppBar to inspect the Database Diagnostics dialog. Here you can verify the schema '
          'version and loaded record counts for grammar types and values, previous-word type/value sets, plain source '
          'sentences, tagged sentences, and word type definitions.\n\n'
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
          'The Privacy tab displays the Privacy Policy text in-app (no network request). The dialog can be closed to return to the app or left open to keep reading.\n\n'
          'At each start, the app posts its identity to stefanronnkvist.com/appdata.php: developer name, app name, package '
          'name, and build date. That public list (appdata.csv) is rewritten only when the build date is newer, and the '
          'report never blocks startup.\n\n'
          'Internet access is also used when you submit the Contact Us form, open or retry Submissions, or tap Upload App '
          'Data. Contact Us sends the name and email you enter, your question, and app diagnostics to the support server. '
          'No user content, device ids, analytics, or advertising networks are used.'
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
              'scoring, settings, data recovery, and offline use.',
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
