# Ludothèque — CLAUDE.md

Personal iPhone app to manage a board game collection: game characteristics, rules overview
(Markdown) and a quick setup checklist. Native Swift + SwiftUI, SwiftData persistence, no backend.

## Language conventions

- Talk to the owner in **French**.
- Code, type names, identifiers, comments and commit messages are in **English**.
- All user-facing UI text is in **French** (the project's development region is `fr`).
  Write French strings directly as SwiftUI string literals (`Text("Réglages")`).

## Stack

- Swift 5 language mode, SwiftUI, **iOS 17.0 minimum**, iPhone only (`TARGETED_DEVICE_FAMILY = 1`).
- SwiftData for local persistence.
- Swift Testing (`import Testing`, `@Test`, `#expect`) for unit tests.
- **No third-party dependency.** Ask the owner before adding any package or tool.
- Xcode 16+ required (the project uses file-system synchronized folders, `objectVersion = 77`).
  The owner uses Xcode 27.

## Project layout

```
Ludotheque.xcodeproj/          Project (synchronized folders: no file list to maintain)
Ludotheque/                    App target sources — any file added here is compiled automatically
  App/                         Entry point (LudothequeApp) and RootView (TabView)
  Models/                      SwiftData models, VersionedSchemas, migration plan, value enums
  Features/
    Collection/                Game list/grid, search, filters, sort
    GameDetail/                Game sheet: badges, rules (Markdown), setup checklist
    GameEditor/                Add / edit form with validation
    Settings/                  JSON export / import, sample data management, about
  Shared/                      Reusable code: Design/ (tokens, palettes), Components/ (views),
                               SampleData/ (first-launch example games, seeder, preview container),
                               formatters, Markdown, backup
  Resources/Assets.xcassets    App icon, accent color
LudothequeTests/               Swift Testing unit tests (`@testable import Ludotheque`)
```

Because folders are synchronized, **never edit `project.pbxproj` to add or remove source files**:
create the file in the right folder and Xcode picks it up. Only touch the project file for
build settings (and keep it valid: Xcode cannot open a malformed `pbxproj`).

## Architecture rules

- **Organize by feature.** A view used by a single feature lives in that feature's folder;
  move it to `Shared/` only when a second feature needs it.
- **Small, composable views.** Split a view when its `body` gets long or mixes concerns.
- **Logic out of views.** Filtering, sorting, validation, Markdown parsing and import/export
  are plain Swift types (structs/enums) that take values and return values, so they can be
  unit-tested without SwiftUI or a `ModelContainer`.
- **Markdown**: `Shared/Markdown/MarkdownParser` handles the block subset (headings, paragraphs,
  bullet / numbered lists nested by 2-space indentation); inline styles are rendered with
  `AttributedString(markdown:)`. Extend the parser (with tests) rather than adding a dependency.
- **Editing** goes through `GameDraft` (a value copy of a game with validation); nothing touches the
  model until the user saves. Cover photos come from VisionKit's document camera (device only, edge
  detection and crop) or `PhotosPicker`, then `CoverImageProcessor` downsizes them (1600 px max, JPEG).
- **Deleting a displayed game**: pop the screen first, delete in `onDisappear` (never delete a model
  that a visible view still reads).
- **Filtering is done in memory** on the fetched games (a personal collection is small, and
  SwiftData predicates cannot query arrays of Codable values). The Collection screen combines
  `CollectionSearch` (accent-insensitive, every word must match), `CollectionFilter` (reusable
  by the planned suggestion feature) and `CollectionSort` in `CollectionQuery`. Sort order and
  grid / list layout are kept in `@AppStorage`; search and filters reset at launch.
- **Smart search** (`Features/Collection/SmartSearch/`): a sentence typed in the search field
  ("un jeu coop rapide pour 5") becomes a `SmartSearchInterpretation` (a `CollectionFilter` plus
  keywords). `SmartSearchInterpreter` uses Apple's on-device model (`FoundationModels`, guarded by
  `#if canImport` and `@available(iOS 26.0, *)`, free and private) when Apple Intelligence is
  available, otherwise the tested French rules of `SmartSearchParser`. Keywords matching no game
  are dropped (`resolved(against:)`). No network, no API key.
- A game can be deleted from Settings while it is shown in the Collection tab: `CollectionView`
  drives its `NavigationStack` with a path and pops deleted games.

### SwiftData and future-proofing

- Every schema version is a `VersionedSchema` (`SchemaV1`, `SchemaV2`, …) and the container is
  built with a `SchemaMigrationPlan`. Never change a shipped schema in place: add a new version
  and a migration stage.
- **Stay CloudKit-compatible** (iCloud sync is a planned feature): no `@Attribute(.unique)`,
  every stored property is optional or has a default value, every relationship is optional.
- Each model has a stable `id: UUID` used by import/export to match records.
- Enums are stored as raw values in `…Raw` properties (`statusRaw`, `complexityRaw`,
  `playStylesRaw`) and exposed through typed accessors in `Models/BoardGame.swift`, so adding a
  case never breaks existing data; unknown raw values decode to a sensible fallback.
- `BoardGame` is a typealias to the current schema's model (`SchemaV1.BoardGame`). Always use the
  typealias outside `Models/`.
- Codable value types stored in models (e.g. `SetupStep`) decode tolerantly (`decodeIfPresent`
  with defaults) so new fields can be added later.
- The JSON backup format (`BackupDocument`, with a `formatVersion`) is a separate DTO layer,
  decoupled from the SwiftData models.
  Every game field except `name` is optional: on import, games are matched by `id` and a missing
  field keeps the current value (so partial files, e.g. characteristics only, can be merged).
  A merge import deletes nothing; a replace import also deletes the games absent from the file
  (the confirmation shows the counts, computed by `BackupImporter.summary`). Export
  (`BackupExporter`) writes every field, photos optional, and leaves sample games out.
  `collection/ma-collection.json` is the owner's collection in this format (ids are stable
  UUIDv5 from the name); `ma-collection-images.json` (box covers) and `ma-collection-regles.json`
  (rules overview + setup steps) are partial files for the same games.

### Planned features (do not block them)

Play history (dates, players, winner, scores) · "What do we play tonight?" suggestion
(reuses the collection filters) · import from an online source (e.g. BoardGameGeek) ·
iCloud/CloudKit family sync · game tools (timer, first-player picker, score counter) ·
barcode scan to add a game.

## Visual style ("Vitrine")

Mockups: https://claude.ai/artifact/3jksze9JnNPQQTdKnZyPju (owner-only canvas).

- Simple but vibrant: white / system background, heavy black titles, **one accent color: green**
  (`AccentColor` asset, #0B7F57 light / #1FA571 dark). Strong colors come from the covers.
- Covers are the hero: square cards in a 2-column grid (1 column at accessibility sizes), a large
  cover on the game sheet with the content in a rounded panel overlapping it.
- Games without a photo get a sober generated cover (`GeneratedCoverView`: deep color, thin inset
  frame, small die, serif title) from a stable `CoverPalette` picked from the game's `id` (FNV-1a
  hash). The palette also colors the game's setup progress card.
- "Photos des boîtes" (`CoverPhotoQueueView`, Collection toolbar) chains box photos: tap a game,
  the VisionKit scanner opens, the photo is saved. Scanner and image downsizing live in `Shared/Photos/`.
- Layout constants live in `Shared/Design/DesignTokens.swift`; use them instead of magic numbers.
- App icon (`AppIcon`, light / dark / tinted 1024 px PNGs): deep green, thin inset frame and two
  dice, echoing the generated covers.
- Key numbers are tiles (`GameStatsView`), secondary traits are capsule chips (`GameBadgeView`),
  complexity is five pips (`ComplexityPipsView`).

## UX conventions

- `NavigationStack` per tab, native `Form` / `List`, respect safe areas.
- Support Dynamic Type (no fixed font sizes; use text styles) and dark mode (semantic colors).
  Sizes tied to text use `@ScaledMetric`; image heights (covers) do not scale, so content stays
  reachable at accessibility sizes. Fixed white / black is only used on top of covers.
- Touch targets at least 44 × 44 pt.
- Every icon-only control and every badge has a VoiceOver label
  (`accessibilityLabel`, combine badge contents with `accessibilityElement(children: .combine)`).
- Context menu actions are also VoiceOver actions (`gameActions(for:onEdit:onDelete:)`);
  a long press alone is hard to discover with VoiceOver.
- Destructive actions ask for confirmation; swipe actions use no destructive role so the row
  stays until the deletion is confirmed.
- Use `ContentUnavailableView` for empty states.
- Previews use `PreviewSampleData.container` (in-memory, filled with the sample games).

## Build & test

The project opens directly in Xcode: `open Ludotheque.xcodeproj`, choose the iPhone, then Run.
For a physical device, set your Team once in *Signing & Capabilities* (automatic signing).

Command line (macOS with Xcode):

```bash
# List available simulators
xcrun simctl list devices available

# Build
xcodebuild -project Ludotheque.xcodeproj -scheme Ludotheque \
  -destination 'platform=iOS Simulator,name=iPhone 17' build

# Run the unit tests
xcodebuild -project Ludotheque.xcodeproj -scheme Ludotheque \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

Replace `iPhone 17` with a simulator from the list.

Cloud sessions run on Linux without Xcode: they cannot build or run the tests. In that case,
say so explicitly and ask the owner to build in Xcode and report errors.

## Git workflow

- Small steps that compile; one clear commit per stable step (imperative English subject).
- Never commit `xcuserdata/`, `DerivedData/` or signing secrets.
