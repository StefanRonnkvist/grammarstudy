import 'package:material_ui/material_ui.dart';

/// Presents static guidance for every study area and recovery control.
class HelpTab extends StatelessWidget {
  const HelpTab({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = <({String title, String body})>[
      (
        title: 'Getting Started',
        body:
            'The seven top-level tabs are Games, Grammar, Structure, Sentence, Help, Information, and Privacy Policy. Start in Grammar: choose a category, review its definition and values, then open a value to see matching sentences. Switch examples between plain and tagged forms, then practise in Games. Study content is bundled with the app for offline use.',
      ),
      (
        title: 'Games Tab',
        body:
            'Choose Crossword, Slide, or Drag from the game tabs. Games opens on Drag. Each game tab shows running Correct and Incorrect totals. Scores remain while each game screen is active, including when starting another round, and are not saved between app sessions.\n\n'
            '• Crossword: select a numbered grid cell and type the active word one letter at a time. A cell shared by Across and Down clues lets you choose which word to answer. Complete a word to see correct letters in green and incorrect letters in red; the score counts each entered letter once when its word is first completed. Re-entering or correcting a completed word does not score it again. Revealed words do not add score. Clues give direction, length, and word type. Select a clue or tap its selected grid cell again to see a sentence hint and optionally reveal the word. Hint shows masked words and types for the whole puzzle. Clear Cell clears editable letters in the active word; crossing or revealed letters stay. New Puzzle generates another grid.\n\n'
            '• Slide: drag vertical letter columns until the target letters line up with the horizontal row, then select Submit. The result shows correct letters, and the running score adds every correct and incorrect position on each submission. A repeated Submit without moving the board does not add score; after you move a column, submit again to score the new attempt. Correct positions lock in place. Select the word type for its definition, Hint for a sentence example, or New Word for another round.\n\n'
            '• Drag: drag each word from the word list to its matching blank in the tagged sentence. Correct placements are confirmed by color and become fixed. Every accepted correct placement and every incorrect drop onto a word target is counted; a word dropped outside a target is not scored. An incorrect word stays available to try again. Select New Sentence for another round.',
      ),
      (
        title: 'Grammar',
        body:
            'Choose a category from the inner tabs. Its definition appears above the values when available. Search filters the values as you type and ranks values that start with your search first. Select a value to open its matching sentences. Each result starts as plain text; select it to switch to the tagged structure. Your last selected category is remembered on this device.',
      ),
      (
        title: 'Structure And Sentence',
        body:
            'Structure shows the study sentences with parenthesized grammar tags. Sentence shows the same collection as plain text without tags. Search either list as you type; entries beginning with your search are ranked first.',
      ),
      (
        title: 'Information: Contact Us And Submissions',
        body:
            'Contact Us lets you send a question, correction, or suggestion. The form sends your name, return email, and message along with app diagnostics: package name, app version and build, platform, layout, orientation, and submission time. Submissions loads a remote CSV and shows entries associated with this app. Both features need an internet connection; grammar reference and games use bundled data.',
      ),
      (
        title: 'Privacy Policy',
        body:
            'The Privacy Policy tab displays the privacy policy and warranty terms governing the app, current application version and identity details, and the directory of projects covered by the policy. Study content, the chosen theme, and the last Grammar category stay on your device; reference app data is bundled and synchronized with the hosted project directory. Nothing is collected from you unless you use Contact Us, and that information is used only to reply and to maintain the app.',
      ),
      (
        title: 'Theme And Preferences',
        body:
            'Use the palette icon in the app bar to choose System, Light, or Dark theme. Theme and the selected Grammar category are saved on this device. Game rounds, progress, and scores remain only in memory and are not saved between sessions. On web, saved preferences and study data depend on browser storage and may be removed if site data is cleared.',
      ),
      (
        title: 'Database And Troubleshooting',
        body:
            'Select the storage icon in the app bar to open Database Diagnostics and review loaded grammar, sentence, and definition counts. If study content is missing, choose Restore and wait for the confirmation message. Native builds restore the packaged database when possible; web and native fallback recovery rebuild from the exports bundled with the app. If browser storage was cleared, reopen the app to seed the study data again.',
      ),
      (
        title: 'Offline Use And Privacy',
        body:
            'Grammar categories, definitions, sentence examples, reference app data, and games are bundled with the app and work offline. Internet access is used to send Contact Us, load Submissions, or refresh the published project directory. Contact Us sends your name, return email, question, and app diagnostics described above. The app does not include advertising or analytics packages.',
      ),
      (
        title: 'Study Tips',
        body:
            'Use Grammar to learn a category and find examples. Compare the tagged patterns in Structure with the readable examples in Sentence. Practise vocabulary with Crossword, spelling and word categories with Slide, or sentence structure with Drag.',
      ),
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Help', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Grammar Study connects grammar categories, tagged structures, plain examples, and practice games. Study content is bundled for offline use. This guide explains the main controls and how the app uses data.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            for (final section in sections) ...[
              _buildSection(title: section.title, content: section.body),
              const SizedBox(height: 18),
            ],
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(content, style: const TextStyle(fontSize: 14, height: 1.6)),
      ],
    );
  }
}
