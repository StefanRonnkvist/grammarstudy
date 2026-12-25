# Grammar Study

Current version: **1.0.90+92** (the `version` field of `pubspec.yaml`).

Grammar Study is a Flutter grammar reference and practice app. It combines 12 grammar categories with about 5,500 vocabulary values and a definition for each category, about 5,800 example sentences in both tagged and plain form, and three interactive games. Study content ships with the app, so reference and game features work without a continuous internet connection.

## Features

- **Games tab** - Three practice modes (opens on Drag). Each game displays running Correct and Incorrect totals during play; game rounds, progress, and scores are not saved between sessions:
  - **Crossword:** solve generated 13×13 puzzles from grammar vocabulary. Clues show direction, answer length, and grammar type. Tap a cell to select its word; tap the same cell again for its sentence hint. At crossings, choose which clue to answer. Type letters in the entry field; entered letters stay blue until the whole clue is filled, then show correct and incorrect letters in green or red. The running score counts each entered letter once when a clue is first completed in each puzzle; revealed clues do not score. Totals continue across new puzzles while the game screen remains active. Open a clue or select its active cell again for a sentence hint and optional reveal. Hint shows masked puzzle answers and word types; Clear Cell clears editable letters in the active word; New Puzzle creates another grid.
  - **Slide:** drag vertical letter columns to align the hidden answer with the target row. Submit to check the answer; each position adds to the correct or incorrect total on submission, and correct positions lock while other columns remain movable. Moving any column resets that submission so the new positions can be scored. View the word-type definition, get a sentence hint, or choose New Word.
  - **Drag:** rebuild tagged sentences by dragging words into matching blanks. Correct placements are confirmed by color and become fixed; each correct placement and each incorrect drop onto a target are counted, while incorrect drops flash the unmatched targets and leave the word available to retry.
- **Grammar tab** - Browse grammar categories and their definitions and values, search as you type, and open sentences matching a value. Matching examples switch between plain and tagged text with the matched word highlighted.
- **Structure tab** - Search tagged sentence examples.
- **Sentence tab** - Search the same sentence collection without grammar tags.
- **Help tab** - Read comprehensive guidance for navigation, game controls and scoring rules, category search, theme selection, diagnostics, database recovery, and offline use. Includes instant keyword search across all guide sections.
- **Information tab** - Contact Us sends questions, corrections, or suggestions; Submissions fetches remote entries associated with this app and shows them as cards with App, Version, Series, Content, and Date Time. Upload App Data sends the app identity (developer, app name, package name, build date) to `https://stefanronnkvist.com/appdata.php`, which rewrites this app's row in the public `appdata.csv`.
- **Privacy tab** - Displays the Privacy Policy inside the app as a dialog (no network request). It shows the programmer, package name, version, and date updated, and can be closed to return to the app or left open to keep reading.

- **Theme support** - System, light, and dark modes saved locally.
- **Database diagnostics** - Inspect the schema version and loaded grammar, sentence, and definition counts and restore the bundled database.
- **Local study data** - Study content is bundled. Native builds restore from a bundled Hive database when possible; all platforms can rebuild from bundled exports.
- **Responsive layout** - Game layouts adapt for phones, tablets, and larger screens.

## Platforms

Flutter runner projects are configured for Android, iOS, web, Windows, Linux, and macOS. The repository includes release build tasks for Android APK/App Bundle, web, Windows, and Windows MSIX.

## Package

`com.stefanronnkvist.paid.grammarstudy`

## Getting Started

A suggested study path is to choose a category in Grammar, read its definition and values, open matching sentences, compare plain and tagged forms, and practise in Games. Structure shows tagged examples; Sentence shows the same collection without tags. Search filters as you type and ranks entries beginning with your search first. The Help tab covers game controls, preferences, offline use, and data recovery.

Theme selection (System, Light, or Dark) and the selected Grammar category are saved locally. Game rounds, progress, and running scores are not saved between sessions. Crossword scores letters once per clue per puzzle (reveals do not score); Slide scores every position on each submission and rescoring resets when a column moves; Drag scores correct placements and incorrect target drops. Grammar, definitions, examples, and games use bundled data; Contact Us and Submissions require internet access. Contact Us validates the name (2+ characters), return email, and question (5+ characters), and sends those fields plus app diagnostics (package, version, build, AAB/MSIX artifact version, platform, layout, orientation, and UTC submission time) with a 20-second timeout. Network requests are on demand only; the app includes no ads or analytics.

## Google Play Listing

Store listing copy is maintained in:

- [store_listing/google_play_short_synopsis.txt](store_listing/google_play_short_synopsis.txt) - maximum 80 characters
- [store_listing/google_play_long_synopsis.txt](store_listing/google_play_long_synopsis.txt) - maximum 4,000 characters

- Short synopsis (80-character limit, 77 used):
  Study grammar offline: 12 categories, 5,500+ words, tagged examples, 3 games.

- Long synopsis highlights:
  - 12 grammar categories with definitions, about 5,500 searchable values, and about 5,800 matching examples.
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

Release Android builds are signed when `android/key.properties` exists with `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`; otherwise the release build falls back to the debug signing config. `key.properties`, `*.keystore`, and `*.jks` are gitignored. Use forward slashes or escaped backslashes in `storeFile` — Java properties files treat `\` as an escape character.

## Project Structure

Code is organised into a small app shell, shared core utilities, a local data layer, and focused study features.

```
lib/
  main.dart                 Entry point and startup gate
  app/                      Application shell, bootstrapping, theming, navigation (app.dart facade)
    app_metadata.dart       Display name, developer, package name, version, build date
    bootstrap/              Database startup and failure recovery
    home/                   App bar, top tabs, and tab routing
    theme/                  Light and dark theme construction
  widgets/                  Shared widgets (in-app Privacy Policy dialog)
  services/                 On-demand network services (app-data reporter, web upload)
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
    contact/                Support form, submissions list, and CSV parsing
```

Features with substantial business rules separate pure logic in `domain/` from Flutter UI in `presentation/`; smaller features keep their files simple. Network access is limited to on-demand Contact Us and Submissions actions. App-data persistence remains local to the study database and preferences.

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
| `test/features/contact/` | Submissions CSV parsing, package filtering, contact form validation, URL rules, and remote-fetch widget behavior |
| `test/app/home_screen_test.dart` | Tab routing, theme menu, database diagnostics, tab panes |
| `test/app/privacy_policy_test.dart` | In-app Privacy Policy dialog sections and app metadata |
| `test/services/app_data_reporter_test.dart` | App-data payload fields, `appdata.php` POST, failure handling |

Widget tests that render data-driven tabs use `test/helpers/test_database.dart`,
which seeds a temporary Hive database from the bundled exports so tests never
depend on a previously built one.

When changing a rule in a `domain/` folder, update the matching suite so the
behaviour stays pinned.

## Data Workflow

1. Runtime-ready source exports are stored in [assets/db_exports](assets/db_exports) (12 categories, about 5,500 values, about 5,800 tagged and plain sentences, 12 definitions):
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


## Connectivity And Data

- Grammar categories, definitions, examples, and game data are bundled with the app. Theme and selected grammar category preferences are stored locally; on web, persistence depends on browser storage.
- Contact Us sends the name and email you enter, your question, and app diagnostics (package, version, build, artifact version, platform, layout, orientation, and UTC submission time) to the configured contact endpoint when you submit the form.
- Submissions fetches `https://stefanronnkvist.com/submissions.csv` and filters its entries for the current package. The CSV is not bundled, so this view requires an internet connection. Contact Us posts to the configured `contact.php` endpoint and also requires internet; reference and game content do not.
- At startup the app posts its identity to `https://stefanronnkvist.com/appdata.php` (developer, app name, package name, build date); the report is fire-and-forget and never blocks startup. The same four fields are sent when you tap Upload App Data in the Information tab, which rewrites this app's row in `https://stefanronnkvist.com/appdata.csv`.
- Network requests are otherwise initiated only when using Contact Us or opening Submissions. The Privacy tab displays the policy text in-app and makes no network request.
- No analytics or advertising dependencies are included.

## Developer

Stefan Ronnkvist
