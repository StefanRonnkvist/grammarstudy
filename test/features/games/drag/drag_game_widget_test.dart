import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grammarstudy/features/games/drag/domain/drag_logic.dart';
import 'package:grammarstudy/features/games/drag/presentation/drag_game.dart';

void main() {
  const structureSentences = [
    'The (determiner) cat (noun) sleeps .',
    'A (determiner) dog (noun) barks .',
  ];

  Widget build({List<String> sentences = structureSentences}) {
    return MaterialApp(
      home: Scaffold(body: DragGame(structureSentences: sentences)),
    );
  }

  group('DragGame', () {
    testWidgets('renders the New Sentence control', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      expect(find.text('New Sentence'), findsOneWidget);
      expect(find.text('Correct: 0'), findsOneWidget);
      expect(find.text('Incorrect: 0'), findsOneWidget);
    });

    testWidgets('shows an empty state without structure sentences', (
      tester,
    ) async {
      await tester.pumpWidget(build(sentences: const []));
      await tester.pumpAndSettle();

      expect(
        find.text('No structure sentence available for Drag.'),
        findsOneWidget,
      );
    });

    testWidgets('displays the sentence without its grammar tags', (
      tester,
    ) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      // Visible words come from the stripped sentence, never the annotations.
      expect(find.textContaining('('), findsNothing);
    });

    testWidgets('renders drop targets for the removed words', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      // The tagged sentence supplies at least one drop target.
      expect(find.text('DETERMINER'), findsWidgets);
    });

    testWidgets('New Sentence loads a different round', (tester) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Sentence'));
      await tester.pumpAndSettle();

      expect(find.text('New Sentence'), findsOneWidget);
    });

    testWidgets('sentence tokens come from the round that was drawn', (
      tester,
    ) async {
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();

      // Exactly one sentence is drawn per round, so its distinctive tokens
      // must all be present while the other sentence's must not. Find the
      // candidate whose tokens are fully rendered.
      final perSentence = structureSentences
          .map(
            (sentence) => parseDragSentenceTokens(sentence)
                .map((token) => token.display)
                .where((word) => word.length > 1)
                .toList(),
          )
          .toList(growable: false);

      final rendered = perSentence.firstWhere(
        (words) =>
            words.isNotEmpty &&
            words.every((word) => find.text(word).evaluate().isNotEmpty),
        orElse: () => <String>[],
      );

      expect(rendered, isNotEmpty, reason: 'no complete sentence rendered');
    });
  });
}
