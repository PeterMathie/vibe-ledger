# Frontend fixture implementation — first pass

Branch: frontend/figma-fixtures. Scope agreed 6 December 2026: implement the approved Figma hierarchy directly in Dart, with synthetic fixtures, and hand off local execution and visual verification to Copilot. Main is untouched.

## Authoritative references

Read AGENTS.md, DESIGN_HANDOFF.md, UX_SPEC.md and MONEY_MODEL.md before extending this branch. Figma file r4tjbGrRgQ7mrmU6sB38ZI. Inspected actual high-fidelity design context and render for the reference Home 59:4329, Breakdown 125:2381, Trends 213:21219, Settings 271:20728, Daylight palette 82:10408. Do not use screenshots as app imagery or flatten semantic components into raster screens.

## Implementation sequence

1. Establish Flutter package and four lightweight layers.
2. Translate shared material, tokens, progress controls, list clipping, angular ring and calendar into parameterised widgets.
3. Compose the four representative page layouts with synthetic state.
4. Retrieve original assets, generate platform runners, compile and render locally.
5. Complete remaining component families, documented variants and interactions; compare screenshot outputs for both themes and reference devices.
6. Only then connect canonical SQLCipher data and domain/application queries; integrate Monzo separately under existing security gates.

## Current code layout

- lib/domain/allocation.dart: minimal pure Dart preview models.
- lib/data/fixture_ledger.dart: synthetic provider contract and reconciled November summary fixtures.
- lib/application/preview_state.dart: ephemeral UI preferences.
- lib/presentation/design_system/: shared theme/material, progress, controls, scroll list, ring, calendar and chart.
- lib/presentation/screens/: four representative pages.
- lib/main.dart: fixture-only app and fixed navigation.
- test/frontend_components_test.dart: initial unexecuted fixture, overflow, fade and navigation tests.

No native runner, real authentication, persistence, Monzo integration, production release or security certification is supplied by this branch. No real banking information may be imported.

## Local Copilot handoff

Use an installed stable Flutter SDK (Dart >=3.4). From repository root:

    git switch frontend/figma-fixtures
    flutter create --platforms=android,ios,web --project-name vibe_ledger --empty .
    flutter pub get
    dart format lib test
    flutter analyze
    flutter test
    flutter run -d chrome

Review generated changes; preserve existing lib/, test/, README and design docs. Remove or correct any generated default smoke test that refers to a different application class. Commit generated platform scaffolding separately. Run on an Android/iOS device or emulator as well.

Capture reference-sized Midnight and Daylight screens at 412x925 and 393x852. Compare to the actual Figma renders, then adjust the reusable components, not the page instances. Check scroll/clip behaviour by rendering at least four overflow rows: exactly one overflow track plus the fixed main track should be visible. Verify list alpha fade is present only while more content remains. Check ring gradient stops, center and leader alignment; inspect glass compositing and text fit.

## Known incomplete work (not verified or claimed complete)

- No Flutter/Dart SDK available in this environment; tests and compilation have not been run. Platform folders are deliberately deferred to local Flutter tooling.
- Figma MCP provided high-fidelity context and temporary asset URLs, but local curl could not resolve the Figma hostname. Re-fetch original assets for navigation icons, search, calendar, rotate, lock, leader artwork and other static visual elements using fresh get_design_context asset exports; download and store in versioned assets, preserve native SVG dimensions and declare them in pubspec. Navigation icon slots currently intentionally empty. Some controls are absent pending assets/implementation. Never use temporary asset URLs in runtime.
- Inter font not packaged; platform default typography is a provisional fallback. Import the approved font with appropriate licence and compare metrics.
- Glass/ring/heatmap renderers are initial dynamic implementations, not visual parity. Lighting is provisional fixed/seeded/matte; solar/night mode is disabled pending real implementation, and edge highlights are simplified. Ring leader geometry and editing handles are incomplete. The home daily sheet is only a fixture summary, not the approved glass modal.
- Home calendar is a static reference week; date stepping, weekly/monthly snap, daily detail, ratio editing and rule-based insights remain. Greeting/status are sample display strings, not a financial assessment.
- Breakdown categories and scope work against fixtures; search, Transactions toggle, category drilldown and full financial summary treatments remain.
- Trends uses positive-only illustrative chart buckets and scope switching; proper signed/calendar buckets, selection, range picker, zoom/pan, landscape and responsive variants remain. The chart uses reconciled Home/Breakdown fixture totals, not the independent illustrative Figma Trends amounts. This is not a financial aggregation implementation.
- Settings landing exists; theme and basic lighting preference changes work in memory. Full settings subpage designs, preference persistence, contrast/haptic integration and all privacy/secure actions remain. Haptic toggle currently only sets a preference. No live data, account actions or security bypass.
- Not all 55+ Figma component families/variants have been implemented. Complete families from DESIGN_HANDOFF rather than multiplying widgets for each static master variant. No assertion of pixel parity, screen reader compliance or runtime performance.
- Preview totals and ratios are display-only. Replace with application view models supplied from canonical SQL and domain semantics during integration; do not retain duplicate production calculation logic in widgets.
