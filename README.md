# Grammar Study

Current version: **1.0.82+84** (the `version` field of `pubspec.yaml`).

Grammar Study is a Flutter grammar reference and practice app. It combines categorized vocabulary, definitions, tagged sentence structures, plain examples, and three interactive games. Study content ships with the app, so reference and game features work without a continuous internet connection.

## Features

- **Games tab** - Three practice modes (opens on Drag). Each game displays running Correct and Incorrect totals during play; game rounds, progress, and scores are not saved between sessions:
  - **Crossword:** solve generated puzzles from grammar vocabulary. Clues show direction, answer length, and word type. At crossings, choose which clue to answer. Completed words show correct and incorrect letters in color. The running score counts each entered letter once when a clue is first completed in each puzzle; revealed clues do not score. Totals continue across new puzzles while the game screen remains active. Open a clue or select its active cell again for a sentence hint and optional reveal. Hint shows masked puzzle answers and word types; Clear Cell clears editable letters in the active word; New Puzzle creates another grid.
  - **Slide:** move vertical letter columns to align the hidden answer with the target row. Submit to check the answer; each position adds to the correct or incorrect total on submission, and correct positions lock while other columns remain movable. Reposition remaining columns and submit again to score another attempt. View the word-type definition, get a sentence hint, or choose New Word.
  - **Drag:** rebuild tagged sentences by dragging words into matching blanks. Correct placements are confirmed by color and become fixed; each correct placement and each incorrect drop onto a target are counted, while incorrect words remain available to retry.
- **Grammar tab** - Browse grammar categories and their definitions and values, search as you type, and open sentences matching a value. Matching examples switch between plain and tagged text.
- **Structure tab** - Search tagged sentence examples.
- **Sentence tab** - Search the same sentence collection without grammar tags.
- **Help tab** - Read comprehensive guidance for navigation, game controls and scoring rules, category search, theme selection, diagnostics, database recovery, and offline privacy principles. Includes instant keyword search across all guide sections.
- **Information tab** - Contact Us sends questions, corrections, or suggestions; Submissions shows remote entries associated with this app.
- **Privacy Policy tab** - Read the app's privacy policy and warranty disclaimer, current application version and identity details, and the directory of projects covered by the policy. Powered by hosted single-source policy text (`http://stefanronnkvist.com/privacy%20text.txt`) with bundled offline fallbacks (`assets/privacy text.txt` and `assets/appdata.csv`).
- **Theme support** - System, light, and dark modes saved locally.
- **Database diagnostics** - Inspect loaded grammar, sentence, and definition counts and restore the bundled database.
- **Local study data** - Study content is bundled. Native builds restore from a bundled Hive database when possible; all platforms can rebuild from bundled exports.
- **Responsive layout** - Game layouts adapt for phones, tablets, and larger screens.

## Platforms

Flutter runner projects are configured for Android, iOS, web, Windows, Linux, and macOS. The repository includes release build tasks for Android APK/App Bundle, web, Windows, and Windows MSIX.

## Package

`com.stefanronnkvist.paid.grammarstudy`

## Getting Started

A suggested study path is to choose a category in Grammar, read its definition and values, open matching sentences, compare plain and tagged forms, and practise in Games. Structure shows tagged examples; Sentence shows the same collection without tags. Search filters as you type and ranks entries beginning with your search first. The Help tab covers game controls, preferences, offline use, and data recovery.

Theme selection (System, Light, or Dark) and the selected Grammar category are saved locally. Game rounds, progress, and running scores are not saved between sessions. Crossword scores letters once per clue per puzzle (reveals do not score); Slide scores every position on each submission; Drag scores correct placements and incorrect target drops. Grammar, definitions, examples, and games use bundled data; Contact Us and Submissions require internet access. Contact Us sends your name, return email, message, and app diagnostics (package, version/build, platform, layout, orientation, and submission time). The app includes no ads or analytics.

## Google Play Listing

Store listing copy is maintained in:

- [store_listing/google_play_short_synopsis.txt](store_listing/google_play_short_synopsis.txt) - maximum 80 characters
- [store_listing/google_play_long_synopsis.txt](store_listing/google_play_long_synopsis.txt) - maximum 4,000 characters

- Short synopsis (80-character limit):
  Learn grammar offline with tagged examples and three score-tracked games.

- Long synopsis highlights:
  - Grammar categories with definitions, searchable values, and matching examples.
  - Structure tab for tagged examples and Sentence tab for the same examples without tags.
  - Crossword, Slide, and Drag practice modes with contextual hints and running correct/incorrect totals; rounds, progress, and scores are not saved between sessions.
  - Bundled offline study content, theme options, responsive layouts, and database recovery tools.
  - Contact Us for questions and corrections; Submissions lists remote entries associated with this app.

## Build

```powershell
flutter pub get
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
dart run msix:create --build-windows=false
```

On Windows, `scripts/build-release.ps1` builds a versioned APK, App Bundle, or MSIX from the version in `pubspec.yaml`:

```powershell
.\scripts\build-release.ps1 -Target apk
.\scripts\build-release.ps1 -Target appbundle
.\scripts\build-release.ps1 -Target msix
```

## Project Structure

Code is organised into four clean layers so that features stay independent.

```
lib/
  main.dart                 Entry point and startup gate
  app/                      Application shell, bootstrapping, theming, navigation (app.dart facade)
    bootstrap/              Database startup and failure recovery
    home/                   App bar, top tabs, and tab routing
    theme/                  Light and dark theme construction
  core/                     Shared, feature-agnostic helpers (core.dart facade)
    layout/                 Responsive breakpoints and text measurement
    search/                 Prefix-ranked filtering and sorting
    text/                   Normalization and word matching
    widgets/                Reusable status, search, and dialog views
  data/                     Study database access and schema (data.dart facade)
  features/                 Vertical study slices (features.dart facade)
    games/                  crossword | slide | drag, each with domain + presentation
    grammar/                Category browsing and value-to-sentence dialogs
    structure/              Tagged sentence reference
    sentence/               Plain sentence reference
    help/                   In-app guidance
    information/            Contact and submissions grouping
    privacy/                Single-source privacy policy and warranty tab
    contact/                Support form, submissions list, and CSV parsing
```

Each feature splits into `domain/` (pure logic and models, no Flutter
dependency beyond types) and `presentation/` (widgets). Game rules live in
`domain/` so they can be tested without a widget tree.

## Tests

Game rules, text normalization, and search behaviour are covered by unit tests
that run without a widget tree:

```powershell
flutter test
```

| Suite | Covers |
| --- | --- |
| `test/core/text_and_search_test.dart` | Normalization, word matching, tag stripping, prefix-ranked search |
| `test/data/study_database_service_test.dart` | Seeding from bundled exports, schema versioning, summary counts |
| `test/features/games/crossword/` | Placement rules, puzzle generation, cell navigation, widget behaviour |
| `test/features/games/slide/` | Board generation, alignment evaluation, drag and snap behaviour |
| `test/features/games/drag/` | Sentence tokenizing, round building, drop matching |
| `test/features/contact/` | Submissions CSV parsing, package filtering, contact form validation and URL rules |
| `test/features/privacy/` | Privacy policy tab, app identity, hosted CSV parsing, and bundled asset fallback |
| `test/app/home_screen_test.dart` | Tab routing, theme menu, database diagnostics, tab panes |

Widget tests that render data-driven tabs use `test/helpers/test_database.dart`,
which seeds a temporary Hive database from the bundled exports so tests never
depend on a previously built one.

When changing a rule in a `domain/` folder, update the matching suite so the
behaviour stays pinned.

## Data Workflow

1. Runtime-ready source exports are stored in [assets/db_exports](assets/db_exports):
	- [assets/db_exports/word_type_categories_with_associated_words.json](assets/db_exports/word_type_categories_with_associated_words.json)
	- [assets/db_exports/word_type_definitions.json](assets/db_exports/word_type_definitions.json)
	- [assets/db_exports/sentences_with_word_type.txt](assets/db_exports/sentences_with_word_type.txt)
	- [assets/db_exports/sentences_without_word_type.txt](assets/db_exports/sentences_without_word_type.txt)
2. The bundled native snapshot is stored at [assets/prebuilt_db/assets_database_v1.hive](assets/prebuilt_db/assets_database_v1.hive).
3. At startup, the app opens Hive and checks the schema version. Native platforms prefer the prebuilt snapshot; web and native fallback recovery seed Hive from the exports.
4. The storage icon opens diagnostics for loaded counts and can restore the bundled content. Web data uses browser storage and may be removed when site data is cleared.

## Assets

Runtime/build assets currently used:

- `assets/db_exports/word_type_categories_with_associated_words.json` — grammar categories and values
- `assets/db_exports/word_type_definitions.json` — word-type definitions
- `assets/db_exports/sentences_with_word_type.txt` — tagged sentence structures
- `assets/db_exports/sentences_without_word_type.txt` — plain sentence examples
- `assets/prebuilt_db/assets_database_v1.hive` — bundled prebuilt Hive database used for restore/seed
- `assets/appdata.csv` — bundled snapshot of the hosted project directory covered by the privacy policy
- `assets/privacy text.txt` — bundled snapshot of the hosted single-source privacy policy text

## Connectivity And Data

- Grammar content and reference project data are bundled with the app. Theme and selected grammar category preferences are stored locally; on web, persistence depends on browser storage.
- Contact Us sends the entered name, email, and question together with package, version, build, platform, layout, orientation, and submission-time diagnostics to the configured contact endpoint.
- Submissions downloads a remote CSV and filters its entries for the current package. The Privacy Policy tab displays hosted project details and single-source policy text (`http://stefanronnkvist.com/privacy%20text.txt`), falling back to bundled data (`assets/privacy text.txt` and `assets/appdata.csv`) when offline or restricted by web CORS. Contact Us and Submissions require an internet connection; reference and game content do not.
- No analytics or advertising dependencies are included.

## Developer

Stefan Ronnkvist
