# Vibe Ledger — Home, Breakdown & Trends design handoff

Status: Home, Breakdown, Trends and Settings static design handoff (5 December 2026). Flutter not started. MONEY_MODEL and current security requirements take precedence over historical semantics in this handoff. Runtime verification remains outstanding.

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

Home & Breakdown baseline: 55 component families, 603 master variants; direct master dependencies at their sign-off shown below. Trends extensions are recorded separately in the Trends section. Screen-specific slot content and sample data are not additional architecture requirements. The Flutter implementation should use parametrized widgets rather than reproduce the Figma variant count.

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
- All three allocations use net expenditure (debits minus credits); Income category alone determines budget; unassigned categories omitted. No gross saving progress or secondary withdrawal model. Zero target uses ∞% / −∞% / — according to sign, finite visual fill.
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
5. Document actual dependencies and any limitations. All primary page designs are agreed; proceed with fixture-driven Flutter once engineering gates are addressed.


## Trends — phase 3.10 handoff

### Figma references

- [3.3 Chart foundations](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=193-6168)
- [3.4 Time navigation](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=201-11932)
- [3.5 Portrait Pixel](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=213-21215), [Portrait iPhone](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=213-28071)
- [3.6 Landscape Pixel](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=245-41646), [Landscape iPhone](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=245-45362)
- [3.7 Date range modal](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=225-34695)
- [3.8 Interactions and motion](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=256-42466)
- [3.9 Regression and accessibility](https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=259-42921)

### Component dependencies (actual Figma)

Counts are snapshot specimens, not Flutter widget counts. The table extends the Home/Breakdown baseline above; do not add the counts to baseline totals.

| Family | Current variants | Dependencies / purpose |
| --- | ---: | --- |
| ActivityChart | 145 | GlassCard, FinancialMetric, ChartAxis, ChartBar, ChartSelectionIndicator, ChartLegend |
| ChartBar | 26 | GlassSurface, GlassLighting; 1px theme-bound inside outline |
| ChartAxis | 40 | Text/grid geometry; responsive scale and tick generation |
| ChartSelectionIndicator | 2 | Neutral selected interval overlay |
| ChartLegend | 8 | CategorySwatch instances inside wrapping items |
| DateRangeModal | 8 | GlassModalShell → Content slot → SegmentedControl, InputField ×2, Button and labels |
| GlassCard | 28 | Existing surface/lighting/edge families; 2 neutral chart treatments |
| SegmentedControl | 64 | SegmentedControlTrack, SelectionPill; compact scope and four-way date presets |
| PeriodSelector | 6 | Existing variants plus centered range in both themes |
| ListContent | 52 | ListRow, which inherits CategorySwatch |
| ScrollList | 79 | ListContent, EdgeFadeMask; shared portrait Trends viewport |
| CalendarRangeGlyph | 2 | One glyph per theme, used by Button family |

Reuse existing CategoryList/TransactionList wrappers, navigation, borderless calendar and rotation buttons. No interval details modal. Figma sample variants encode static chart/list data and device dimensions; consolidate in Flutter as parameterised components. The reusable data layer owns buckets, financial totals and state; the renderer never recalculates budget semantics independently.

### Visual and responsive contract

| Reference | Portrait chart | Portrait list viewport | Landscape chart |
| --- | --- | --- | --- |
| Pixel 9a 412×925 | 358×436 | 358×244 | 901×332 |
| iPhone 15 Pro 393×852 | 358×353 | 358×244 | 828×313 |

Four full transaction rows plus a small fifth-row preview if content remains. Shared 48px row / 56px stride; date before time in bottom-right. Neutral chart surface without coloured ambient fades; category hues and glass bar materials retained. Date range centred, symmetric 44×44 chevron bounds, borderless calendar left and rotate right. Landscape omits navigation/list and uses finer aggregation (November: 30 daily buckets instead of 15 two-day buckets).

### Behaviour, calculation and motion

Canonical detailed rules and aggregation schedule: [UX_SPEC §4](UX_SPEC.md#4-trends). Overview → supercategory → category; date range and orientation preserved on scope changes. Week/Month/Year fill dates, edits select Custom, Apply commits, close cancels. Previous/next calendar steps or exact custom duration. Pinch snaps and pans within history bounds; bar selection is an inline inspection state, not a modal. Proposed list behaviour is unchanged by selection. Integer minor-unit aggregation, separate signed stacks, nice axis ticks, DST-aware boundaries, one shared filtered dataset. Motion proposals: 180ms navigation, 120ms selection, 160ms zoom settle, 250ms rotation, 180ms modal dissolve; harmonise with shared motion tokens. Reduced motion 0–100ms.

### Regression and implementation acceptance

112 final screens (56 portrait + 56 landscape); 368 row instances; matching segment sums and scope totals; no detected final screen/chart overflow; 8 date range modal variants use shared shell content slot. 52 landscape back targets corrected, date chevrons enlarged, 26 bar outlines improved. Sampled text contrast 10.18:1 Midnight and 8.26:1 Daylight on neutral chart backgrounds. These are static design estimates, not WCAG certification. Home and Breakdown source variants unchanged by the Trends audit.

Remaining gates: live gesture/transition implementation and playback, real-device safe areas, screen-reader navigation and accessible interval stepping, text scaling, minimum touch targets (including close button), colour-independent readouts, actual glass compositing, reduced motion, empty/refund/mixed-sign data, local timezone/DST, list fade at scroll end and cross-page regression. No executable Trends prototype was wired through the available Figma interface. Settings design is now agreed; runtime verification remains open.

---

## Phase 4 — Settings and Matte handoff

Figma Settings page `119:13626` (https://www.figma.com/design/r4tjbGrRgQ7mrmU6sB38ZI/Vibe-Ledger?node-id=119-13626). All seven canonical views × Pixel 9a/iPhone 15 Pro × Midnight/Daylight = 28 editable screen frames. Shared foundations `271:20674`; landing `271:20725`; account `271:21072`; appearance `271:21355`; categories `271:21790`; budget `271:22329`; accessibility `271:23092`; privacy `271:23479`; modal/state review `273:22986`; material comparison `274:23884`.

- Existing NavigationBar, Button, ControlRow, GlassCard, InputField, CategoryFilterPill, PillGroup content slot, CalendarGridBase content slot, DatePickerCell, GlassModalShell content slot, AllocationEditor and BudgetProgressCard remain dependencies. No copied AllocationEditor. Six shared switch/navigation-row master components (four switch states, two theme rows); grouping into sets was not supported by the tool. Existing SegmentedControl set `134:1216` extended from 64 to 74 variants, 20 screen compositions migrated to instances; generic 2/3 options and first/second/third states. Content scroll configured on all 28 frames. Budget page uses exact device-width editor; widened viewport prevented label clipping. The iPhone budget page intentionally scrolls.
- Material variable collection `VariableCollectionId:32:172` now has Default and Matte `273:1`. Existing shared surface/rim/glow tokens have Matte values, normal values retained. 110 shared lighting, 32 edge-highlight and 26 financial-body opacity bindings, plus 54 paired solid/gradient arc or heatmap layers within existing masters (not new page variants). Variable opacity is percentage-based. Original gradient paints restored after failed direct paint-variable binding; temporary paint variables removed. Visual comparison verifies normal and Matte ring, progress card, heatmap, category bars and neutral surface in both themes. This is a representative static comparison, not exhaustive visual regression of every existing screen. Lighting selection and day-following computation are runtime behaviours. See UX_SPEC Settings for decisions and remaining gates.
- Static audit: all 28 canonical screens use Inter and show no detected horizontal/direct section overflow. Representative screenshots checked; verify remaining state/accessibility detail and actual device safe areas, live interactions and contrast in Flutter. No executable Figma prototype verified.

Remaining implementation gates: strict-local Monzo auth and category availability, native auth/key access, encryption migrations, signed/zero-actual renderings, real-device accessibility and contrast. No full WCAG or runtime acceptance claimed.

### Post-handoff changes — 5 December 2026

- Budget Settings board 271:22329: remove manual budget editor/default ratio selector; existing Home editor with percentage-only labels, empty centre and no lock, always editable; historical range Apply; global recurring start day. All four device/theme variants updated; Home editor unchanged. Historical range specimens and month picker revised. Income-derived Home values remain illustrative until live data.
- Categories board 271:21790: shared 34px pills match Breakdown Search; assigned outlines use category fade; unassigned neutral; future Flutter auto-generates/replaces colour pairs on assignment/reassignment (no historical colours).
- Accessibility board 271:23092 and review specimens: preview and controls aligned at native 358/326px widths with 16px inset; progress card uses native 358×80 dimensions.
- Privacy board 271:23479: mandatory device authentication now required; optional biometric toggle still needs design removal. No backend, cloud database, backup or credentials in logs. See AGENTS.md.
- The prior audit describes static specimens, not a working Flutter implementation. Any example amounts or positive-only charts must follow MONEY_MODEL at runtime (including net negative and zero-target cases).
