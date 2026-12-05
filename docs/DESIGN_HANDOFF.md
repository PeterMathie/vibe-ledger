# Vibe Ledger — Home & Breakdown design handoff

Status: design sign-off, phase 2.15.10 (2026-12-05). Flutter implementation has not started. The next design phase is Trends; Settings follows. This is the current approved design reference for Home and Breakdown, superseding conflicting historical UI proposals in UX_SPEC.md (not the underlying financial model).

## Figma references

- [Design system component catalog](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=185-18140)
- [Shared implementation contract](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=185-18253)
- [Design sign-off and workflow](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=185-18281)
- [Palette](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=5-16)
- [Accessibility acceptance](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=177-35574)
- [Home Pixel](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=59-4328), [Home iPhone](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=62-6577)
- [Breakdown overview](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=125-2379), [search and pickers](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=134-4161)
- [Prototype](https://www.figma.com/proto/r4tjbGrRgQ7mrmU6sB38ZI/Untitled?node-id=73-9462)

## Actual component hierarchy

55 component families, 603 master variants; direct master dependencies shown below. Screen-specific slot content and sample data are not additional architecture requirements. The Flutter implementation should use parametrized widgets rather than reproduce the Figma variant count.

| Family | Variants | Direct master dependencies |
|---|---:|---|
| GlassSurface | 6 | — |
| GlassLighting | 1 | — |
| EdgeHighlights | 40 | — |
| EdgeFadeMask | 7 | — |
| GlassCard | 26 | GlassSurface, GlassLighting, EdgeHighlights |
| GlassModalShell | 2 | GlassSurface, GlassLighting, Button |
| FinancialMetric | 22 | — |
| ProgressBar | 20 | GlassSurface |
| SegmentedProgressBar | 36 | ProgressBar |
| BudgetProgressCard | 16 | GlassCard, FinancialMetric, ProgressBar |
| FinancialSummaryCard | 10 | GlassCard, FinancialMetric, SegmentedProgressBar |
| ControlSurface | 26 | — |
| SelectionPill | 16 | ControlSurface |
| InputSurface | 2 | ControlSurface |
| ActionButtonSurface | 2 | ControlSurface |
| SegmentedControlTrack | 4 | ControlSurface |
| SearchGlyph | 2 | — |
| Button | 16 | ActionButtonSurface, ControlSurface, SearchGlyph |
| SearchButton | 4 | Button |
| CalendarIcon / Midnight | 1 | Button |
| CalendarIcon / Daylight | 1 | Button |
| SegmentedControl | 28 | SegmentedControlTrack, SelectionPill |
| InputField | 12 | InputSurface, CalendarIcon (both themes), SearchGlyph |
| ControlRow | 4 | InputSurface |
| CategoryFilterPill | 8 | SelectionPill |
| PillGroup | 1 | slot content |
| DatePartSelector | 6 | SelectionPill |
| PeriodSelector | 4 | — |
| MonthHeader | 2 | PeriodSelector, SearchButton |
| NavigationItem | 16 | four navigation icon masters |
| NavigationBar | 8 | NavigationItem |
| Icon / Home | 1 | — |
| Icon / Breakdown | 1 | — |
| Icon / Trends | 1 | — |
| Icon / Settings | 1 | — |
| CategorySwatch | 20 | — |
| ListRow | 22 | CategorySwatch |
| ListContent | 24 | ListRow |
| ScrollList | 51 | EdgeFadeMask, ListRow, ListContent |
| TransactionList | 7 | ScrollList |
| CategoryList | 1 | ScrollList |
| CalendarGridBase | 1 | slot content |
| WeekdayHeading | 4 | — |
| CalendarCellBase | 26 | GlassSurface, GlassLighting, EdgeHighlights, SelectionPill |
| DatePickerCell | 10 | CalendarCellBase |
| CalendarCell | 16 | CalendarCellBase |
| SpendingGradientLegend | 2 | — |
| CalendarGrid | 8 | PeriodSelector, WeekdayHeading, CalendarGridBase, SpendingGradientLegend |
| AllocationRing | 14 | GlassLighting, FinancialMetric |
| BoundaryHandle | 2 | GlassSurface |
| LockToggle | 4 | Button |
| AllocationEditor | 16 | AllocationRing, LockToggle, BoundaryHandle |
| DailySpendingModal | 6 | GlassModalShell, Button, FinancialMetric, TransactionList |
| Skeleton | 4 | — |
| SkeletonSection | 12 | Skeleton, GlassSurface |

## Visual and responsive contract

- Midnight and Daylight share semantic tokens and geometry. See the Figma palette for full exact values. Updated text tokens: Midnight secondary #BAC5D2; Daylight secondary #414C54, success #14583D, warning #70470C, error #932B3E.
- Interactive/selected border tokens: Midnight #7D899B/#A8B5C5; Daylight #68756F/#46544F. Selected outlines 2px where appropriate; do not rely on hue alone.
- Shared GlassSurface, GlassLighting, EdgeHighlights, GlassCard and GlassModalShell define the material. Keep informational cards illuminated and ordinary controls neutral. Lighting modes: randomised (stable seed), fixed, environmental (solar azimuth/elevation using local time/coarse location; no continuous GPS; diffuse night backlighting), off.
- Pixel 9a reference 412×925, iPhone 15 Pro 393×852; content width 358 in both references, adapt to actual available width and text scaling. Bottom navigation stays fixed; do not clip values.
- Home ring thickness 32px, gaps 5px, diameters 208px Pixel and 192px iPhone in the reference. Preserve leader alignment and collision avoidance. Approved angular gradient is sampled along each arc, not across the radial thickness. Base fill opacity .24; endpoint colour opacity .95. Normalized positions: 0, .125, .25, .375, .5, .625, .75, .875, 1. Midnight alphas: .95, .75, .46, .20, .10, .20, .46, .75, .95. Daylight: .95, .81, .59, .42, .34, .42, .59, .81, .95. Same category colours and segment geometry. No flat central plateau.
- Home progress cards 80px, summary cards 88px, shared progress tracks 12px. Home has two progress rows, with red overspend and green additional saving; Breakdown uses red total over-allocation and category-coloured scoped overflow. The Overview mixed bar normalizes composition if over 100%.
- Calendar cells 46px with 6px gaps in Home; picker width 326, 5px gaps, seven day columns or three month/year columns. Preserve weekday alignment and blank days outside the selected month in the picker. Adjacent-month Home cells retain readable text and muted surfaces.
- Rows 56px, category swatches 40px. Shared viewport clips content and applies a bottom alpha fade only when content continues below the viewport; remove fade at scroll end. Figma uses native masked content variants because slot content bypasses alpha masks. Flutter should use actual scroll state rather than static sample variants.

## Home behaviour

- Greeting and two-part financial insight summary above the ring; status alone uses semantic colour. Use the deterministic FinancialInsightEngine described in UX_SPEC §2.6.
- Weekly calendar by default, vertical snap to expanded monthly view; greeting/ring scroll out, navigation and legend stay accessible. Period navigation and weekly/monthly selection must use actual dates.
- Allocation editing unlocked explicitly; adjacent boundaries redistribute between neighbouring categories, total always 100%; save on release, monthly inheritance per agreed budget rules. Provide accessible increment/decrement alternative. 
- Daily expenditure opens shared bottom-anchored glass modal; viewport expands to the available height. Total spending and daily allowance visible; transaction list uses shared rows and overflow fade. 
- Use the agreed money model; sample amounts are illustrative, not persisted data.

## Breakdown behaviour

- Overview/Living/Fun/Saving scope selector, Categories/Transactions view selector, month header and search. No duplicate total spending card. Category rows ranked by amount, display category, supercategory, amount and share. Transactions grouped by date, signed amounts; drill into a category in place and retain the scope and financial summary; return restores category list state.
- Living/Fun net included spending; Saving gross contributions against target, withdrawals not income. Net saving movement is secondary. Transfers neutral; excluded records remain visible/searchable but not included in budget totals. Total over-allocation uses net spending plus gross saving contributions vs total target. Zero targets require explicit no-target handling.
- Bank categories authoritative: no individual transaction category editing or local recategorisation. Settings maps whole bank categories to supercategories. Legacy Explorer transaction editor proposals are not part of this approved design.
- Search is a centered content-sized modal. Fuzzy query always enabled; Date and Amount collapsed by default, expand in place. Date operators Between/Before/After/On; amount Between/Under/Over/Exactly; selecting active operator clears it. Between uses two inputs; other operators one. Category opens separate picker with wrapping group pills and group select-all. Criteria AND; selected categories OR. Date picker day/month/year selector shares full width; back clears edited date only, confirm applies it. Preserve other criteria. Confirm/action remains accessible as content grows; native keyboard and actual filter persistence remain implementation work.

## Motion and feedback

| Interaction | Duration | Haptic |
|---|---:|---|
| Lock toggle | 200ms | selection |
| Scope/view change | 220ms | selection |
| Period change | 280ms | selection |
| Page change | 320ms | selection |
| Numeric/progress changes | 180ms | none |
| Drilldown / return | 240ms | light / none |
| Modal open / close | 240 / 200ms | none |
| Filter expansion | 180ms | none |
| Operator/category selection | 150ms | selection |
| Date level | 180ms | selection |
| Apply date/categories | 240ms | none |
| Show results | 240ms | light |

Reduced motion: 100ms where appropriate; native scroll no haptic; independent haptics setting.

## Accessibility and verification

Normal text >=4.5:1, required non-text >=3:1, minimum 44×44 logical px touch regions without overlap, 12px compact reference text, larger text must reflow. Announce date, amount, category, status, selected/locked state, focus and scroll content. Verify glass contrast against actual composited backgrounds and lighting settings; test screen readers, accessible ring alternatives, reduced motion and dynamic text on real devices.

Design regression completed: 127 screens (28 Home, 76 Breakdown, 23 prototype states), 104 design renders visually reviewed, 23 prototypes text/position comparison matched, 7,558 visible text layers fit their containers, 104 list viewports checked, 40 visible arcs across 14 ring variants verified. 16,542 component instances, zero broken references, cycles, duplicate variants or screen bounds failures; 114 transitions structurally valid, all 23 states reachable, no overlapping tap targets. Live manual prototype playback and actual app runtime are not verified. Dynamic selection/filtering, scrolling, gestures, allocation persistence, semantics and real-device accessibility remain acceptance gates.

## Component-first workflow

1. Check existing tokens and master families before making new components. Reuse structural as well as visual foundations.
2. Add properties or purposeful variants rather than duplicate controls. Do not turn static sample data into Flutter widget types.
3. Preserve master IDs and meaningful overrides when migrating. Check both themes and reference device sizes, clipping, text bounds, and interactions.
4. Every review board should have a clear title, short description, labeled examples and relevant acceptance criteria. Match the existing Breakdown review-board presentation style.
5. Document actual dependencies and any limitations. No Flutter implementation until all app page designs are agreed. Trends is next.
