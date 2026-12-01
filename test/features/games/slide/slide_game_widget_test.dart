import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grammarstudy/features/games/crossword/domain/crossword_models.dart';
import 'package:grammarstudy/features/games/slide/presentation/slide_game.dart';

void main() {
  const candidates = [
    CrosswordCandidate(word: 'cat', type: 'Noun'),
    CrosswordCandidate(word: 'tap', type: 'Verb'),
    CrosswordCandidate(word: 'pat', type: 'Noun'),
    CrosswordCandidate(word: 'rat', type: 'Noun'),
  ];

  const sentences = ['The cat sat on the mat.', 'A dog barked loudly.'];
  const definitions = {'noun': 'A person, place, or thing.'};

  Widget build({List<CrosswordCandidate>? words}) {
    return MaterialApp(
      home: Scaffold(
        body: SlideGame(
          candidates: words ?? candidates,
          sentences: sentences,
          definitionsByWordType: definitions,
        ),
      ),
    );
  }

  group('SlideGame', () {
    testWidgets('renders the three controls', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      expect(find.text('Hint'), findsOneWidget);
      expect(find.text('Submit'), findsOneWidget);
      expect(find.text('New Word'), findsOneWidget);
      expect(find.text('Correct: 0'), findsOneWidget);
      expect(find.text('Incorrect: 0'), findsOneWidget);
    });

    testWidgets('reports an empty board without candidates', (tester) async {
      await tester.pumpWidget(build(words: const []));
      await tester.pumpAndSettle();

      expect(find.text('No slide word available.'), findsOneWidget);
    });

    testWidgets('shows the drawn word type as a tappable label', (
      tester,
    ) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      // Only the drawn target word's category is labelled, and the board is
      // random, so assert against whichever type was actually selected.
      final types = candidates.map((c) => c.type).toSet();
      final shown = types.where(
        (type) => find.text(type).evaluate().isNotEmpty,
      );
      expect(shown, isNotEmpty, reason: 'no word type label rendered');
    });

    testWidgets('opens the definition dialog from the word type label', (
      tester,
    ) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      // Tap whichever type the random board actually drew.
      final types = candidates.map((c) => c.type).toSet();
      final drawn = types.firstWhere(
        (type) => find.text(type).evaluate().isNotEmpty,
      );
      await tester.tap(find.text(drawn).first);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(drawn), findsWidgets);
    });

    testWidgets('submitting shows a correct-letter counter', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Correct letters:'), findsOneWidget);
      final result = tester
          .widget<Text>(find.textContaining('Correct letters:'))
          .data!;
      final match = RegExp(r'Correct letters: (\d+)/(\d+)').firstMatch(result)!;
      final correctCount = int.parse(match.group(1)!);
      final totalCount = int.parse(match.group(2)!);
      expect(find.text('Correct: $correctCount'), findsOneWidget);
      expect(
        find.text('Incorrect: ${totalCount - correctCount}'),
        findsOneWidget,
      );
    });

    testWidgets('New Word regenerates the board', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Word'));
      await tester.pumpAndSettle();

      expect(find.text('Submit'), findsOneWidget);
    });

    testWidgets('Hint opens a dialog with a sentence', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hint'));
      await tester.pumpAndSettle();

      expect(find.text('Slide Hint'), findsOneWidget);
    });
  });
}
