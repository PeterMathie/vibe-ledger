# UX Specification

> **Current design reference:** [Home & Breakdown design handoff](DESIGN_HANDOFF.md) records the approved Figma designs and shared component contracts. Where older Home, Explorer or Search proposals below conflict with the handoff, the handoff takes precedence for those pages. The financial insight engine in §2.6 remains applicable. Trends has completed its static design handoff; Settings remains pending. See §4 for the current Trends requirements.

## 1. Design principles

- Dense enough to be useful; not finance-dashboard clutter.
- Numbers first, decoration second.
- Red only means the user has crossed a meaningful target.
- Every aggregate must be traceable to transactions.
- Do not hide logic behind unexplained exclusions.
- Avoid modal-heavy flows.
- Mobile-first.
- Dark/light theme can follow system; colour semantics must survive both.
- Accessibility: do not rely on colour alone for over/under state.

---

## 2. Home

### 2.1 Header

Show:
- active month;
- budget base;
- sync freshness/status.

### 2.2 Allocation control

Preferred visual: draggable donut/ring with three segments.

Requirements:
- Living / Saving / Fun;
- percentages displayed explicitly;
- £ target displayed explicitly;
- total locked to 100%;
- drag boundaries;
- tap to enter exact percentage;
- Reset to default allocation;
- changes affect current month only unless user chooses "set as future default."

### 2.3 Super-category cards

Living:
```text
£1,284 / £1,500
£216 left
85.6%
```

Fun:
```text
£684 / £600
£84 over
114%
```

Saving:
```text
£720 contributed / £900 target
£180 to go
Net savings movement: -£430
```

### 2.4 Runover

See Product Spec.

Tap card/runover:
- Explorer filtered to current month + super-category.

### 2.5 Heat map

Calendar month grid.

Must:
- show date number;
- use continuous neutral→green→red scale;
- provide legend;
- tap any day;
- expand calendar in-place for more detail.

Tap:
- Explorer exact-date filter.

### 2.6 Financial health summary

A compact, personalised greeting above the allocation ring (e.g. "Hi Peter,") followed by one summary sentence composed of two independent parts:

```text
On track — room for more fun.
Overspending — ease off discretionary spending.
On track — savings ahead of target.
Off track — prioritise savings.
```

- Part 1 communicates overall financial status; part 2 communicates the highest-priority compatible observation or action.
- Colour only the status using the semantic success/warning/error palette; the wording must also communicate meaning without colour.
- No separate glass card, icon or explanatory paragraph. Keep it on one line where possible; allow wrapping at narrow widths or large text sizes rather than truncating meaningful content.
- The greeting and summary scroll out with the allocation ring when the calendar expands.
- Use the user's preferred name when available, otherwise a generic greeting. Do not hard-code the example name.

#### Rule-based financial insight engine

Use a shared, local, deterministic `FinancialInsightEngine`, independent of widgets and persistence. No LLM, network service or machine learning dependency. It should be reusable in Home, Breakdown and Trends.

Inputs: selected budget period and its progress, Living and Fun actuals/targets, Saving progress/target (using the existing money model), upcoming essential commitments, available funds, and spending history where reliable. Distinguish scheduled bills from discretionary spending; front-loaded rent must not automatically trigger a spending-pace warning.

Evaluate all applicable rules, then choose an overall status by severity and one compatible insight by priority. Suggested descending status precedence:

1. Financial shortfall: funds insufficient for essential commitments.
2. Over budget: actual expenditure has exceeded a relevant spending allocation.
3. At risk: projected overspending or upcoming commitments threaten the plan.
4. Off track: savings behind schedule, without a higher-priority problem.
5. On track: spending and savings consistent with the plan.
6. Ahead of target: positive progress supported by the complete picture.

Positive insights can coexist with negative statuses when useful, but cannot obscure urgent problems. Never recommend extra Fun spending unless remaining essentials and savings commitments are affordable. Do not treat unused Fun as an obligation to spend. For incomplete/stale data or zero targets, avoid unsupported conclusions and divide-by-zero; use a neutral fallback or suppress the relevant rule. For closed periods, use retrospective wording rather than suggesting spending in the past.

#### Message library and variation

Keep financial semantics separate from language. Each status and insight has a stable semantic ID, priority, compatibility constraints and a central list of equivalent phrases. Choose from approved alternatives only after the financial decision has been made.

| Semantic meaning | Example interchangeable phrases |
| --- | --- |
| On track | On track; Looking good; Right on budget |
| Over budget | Over budget; Overspending; Spending too much |
| Savings ahead | savings ahead of target; ahead on savings; savings going strong |
| Fun headroom | room for more fun; enjoy a little more; room for a treat |
| Reduce spending | ease off spending; time to cut back; slow down a little |

Target an initial library of approximately six core statuses, 20–25 insights and three phrase alternatives per meaning. Six statuses × 25 insights × 3 × 3 yields 1,350 theoretical combinations, before compatibility filtering; it is not a target for unique displayed messages.

Select wording with a stable seed derived from local date, budget period and semantic status/insight IDs. The same financial state on the same day produces the same wording; meaningful changes update the message promptly. Language variation must never change severity, certainty, advice or financial meaning. Avoid contradictory, repetitive or grammatically incompatible combinations. Keep phrasing encouraging, concise and non-judgmental.

#### Acceptance criteria

- Multiple matching rules resolve deterministically; urgent shortfall/overspending cannot be hidden by positive insights.
- A scheduled essential bill does not by itself cause a false pace warning.
- Fun encouragement is blocked when future essential commitments, savings commitments or available funds are uncertain or insufficient.
- Repeated evaluation with identical inputs and date returns identical wording; a new date can select a different equivalent phrase.
- Test zero allocations, refunds, incomplete data, stale sync, historical periods and threshold boundaries.
- Test message compatibility, colour-independent meaning and wrapping at accessibility text sizes.
- Exact forecasting thresholds and complete phrase library are to be finalised during design; no Flutter implementation until the page designs are agreed.

---

## 3. Explorer

Explorer is the central detail screen.

### 3.1 Header summary

For active filters:
- total included spend;
- total excluded spend if non-zero;
- transaction count;
- selected period;
- selected category/super-category if applicable.

For exact-day drill-down:
- total;
- % of monthly spendable budget;
- Living/Fun split;
- category split.

### 3.2 Breakdown visual

Use a simple proportion/list visual, not an unnecessary pie if labels become hard to read.

Each category row:
- name;
- amount;
- percentage of current filtered total;
- expandable merchant/transaction children where useful.

### 3.3 Transaction list

Each row:
- date/time;
- merchant/description;
- amount;
- category;
- super-category indicator;
- type indicator if not ordinary Spend;
- excluded badge if excluded.

### 3.4 Transaction editor

Actions:
- category;
- event type;
- budget scope include/exclude;
- split;
- note;
- remember rule;
- undo.

Avoid exposing accounting jargon unless necessary. Suggested user-facing type labels:

```text
Purchase
Income
Put into savings
Taken from savings
Transfer between my accounts
Refund
Reimbursement
Credit-card payment
Ignore / neutral
```

---

## 4. Trends

Status: 3.10 design handoff (2026-12-05). Final Figma layout and static regression audit are complete; live interactions and runtime accessibility remain implementation gates. See [DESIGN_HANDOFF.md](DESIGN_HANDOFF.md) for actual component dependencies and Figma references.

### 4.1 Purpose and scope

Graph-first historical financial explorer, not a budget comparison dashboard. Four single-select scopes: Overview, Living, Fun, Saving. Overview stacks the three supercategories; a supercategory stacks its constituent categories; an individual category uses a single series. Scope and category rows drill down in place; Back returns to the parent. Preserve the visible time window and orientation. No budget target overlay, category/transaction toggle, transaction editing or interval-details modal.

### 4.2 Portrait and landscape

Portrait: scope selector (with back control where applicable), borderless calendar-range icon on left, horizontally centred date range with symmetric previous/next chevrons, borderless rotation icon on right. No page title or separate preset row. Chart shows scoped total, category identity and aggregation label in its top-right corner. Contextual category/transaction list and fixed NavigationBar below. Overview lists supercategories; scope lists categories; category lists read-only transactions, with category swatch, merchant, signed amount and date before time in bottom-right (e.g. 12 Nov · 14:32); no separate date headers. Include year when ambiguous. Shared viewport: four full transactions plus a faded peek at the fifth if more content exists; 244 logical px at reference sizes (48px row, 56px stride). Remove fade at scroll end; adapt for enlarged text. Extra vertical space belongs to chart: 436px Pixel 9a, 353px iPhone 15 Pro at 358px chart width.

Landscape is graph-dominant fullscreen mode: same scope/date/rotation controls in one row, wrapping category legend for stacked charts, no transaction list or bottom navigation. Pixel reference 925×412, chart 901×332; iPhone 852×393, chart 828×313. Rotate preserves scope and exact date range, reaggregates for available width, and returns to the corresponding portrait state. Respect safe areas and text scaling. Tappable legend drilldown follows the same category hierarchy. No change to other pages' orientation behaviour.

### 4.3 Time navigation and zoom

Calendar-range button opens the shared date range modal. Week / Month / Year / Custom are mutually exclusive. Presets populate both fields with calendar-aligned bounds (week starts Monday); manual edits select Custom. Selecting a preset replaces draft dates. Apply commits valid dates; close discards draft changes. Default proposed range: current calendar month, Overview. Previous/next steps by selected calendar week/month/year, or by the actual custom duration; after a gesture, use the visible range duration unless it is explicitly aligned to a selected preset. Show actual date/time bounds. Exact custom range is not snapped until a pinch gesture. Date-only end is inclusive in UI, exclusive next-day boundary internally.

Pinch adjusts duration continuously, snapping on release to the nearest stop around the gesture focal date. Horizontal drag pans at current zoom, clamped to available history. Minimum duration six hours, maximum all available history (no arbitrary cap). Single tap selects/highlights a bucket and displays exact interval and value inline, not a zoom or modal; tap another bucket to move selection, tap again to clear. Proposed inspection behaviour: list stays scoped to visible range rather than filtering by selected bar. Clear selection when scope/range changes; preserve scope and range on rotation. Accessible alternatives to pinch, pan and bar selection are required.

Reference aggregation schedule (natural intervals and partial bins take precedence over precise counts):

| Range | Portrait | Landscape |
| --- | --- | --- |
| 6 hours | 30 min | 15 min |
| 12 hours | 1 hour | 30 min (responsive) |
| 1 day | 2 hours | 1 hour (responsive) |
| 3 days | 6 hours | 3 hours (responsive) |
| 1 week | 12 hours | 6 hours |
| 1 month | 2 days | 1 day |
| 3 months | 1 week | ~3–4 days (responsive) |
| 6 months | 2 weeks | 1 week (responsive) |
| 1 year | 1 month | half-month |
| 18 months | 1 month | 3 weeks |
| 2 years | 2 months | 1 month (responsive) |
| 3 years | 1 quarter | ~6 weeks (responsive) |
| 5 years | 6 months | 1 quarter (responsive) |
| 10 years | 1 year | 6 months (responsive) |
| All history / Custom | adaptive | adaptive, finer where useful |

Aim ~12–16 portrait and ~24–31 landscape buckets, allowing natural exceptions (18-month portrait: 18 bars). November reference is 15 two-day buckets portrait and 30 daily buckets landscape. Use local calendar boundaries, DST-aware timestamps and non-overlapping half-open intervals; include partial bins, never assume months have 30 days.

### 4.4 Chart calculation and material

Use neutral GlassCard without coloured ambient background fades; retain category-bound translucent bars, subtle glass reflections, and 1px high-contrast inside outlines. Approximately 80% bar width, 20% horizontal gap, no gaps within stacks. Neutral gridlines, natural time labels and stable category order; no invented category palette. Use FinancialMetric for scoped totals. Y axis includes zero and fits tallest positive and deepest negative stacks separately, not individual segments. Aim four–six grid intervals using nice steps 1, 2, 2.5, 5 × powers of ten; minimum £1 for GBP. Round bounds outward. Empty state keeps a usable axis and honest messaging. Refunds may extend below zero; no clipping or misleading netted heights. Preserve exact values in summaries and accessible readouts.

Use canonical money model: Living/Fun net included spending, refunds reduce expenditure; Saving gross included contributions, withdrawals not income, net movement secondary; transfers neutral. Overview combines primary series without treating saving as consumption. Excluded/neutral records must not silently enter included totals. Aggregate integer minor units from one scoped/time-filtered dataset for bars, list and totals. Reconcile algebraic sum of positive/negative stacks, not rounded labels. Figma values are illustrative; do not persist them. No new include-excluded control unless separately agreed.

### 4.5 Date range modal

Only Trends modal. Centred shared GlassModalShell with content slot, shared SegmentedControl (Week / Month / Year / Custom), two InputField instances and Apply Button. Reuse Breakdown day/month/year picker, DatePartSelector, CalendarGridBase, WeekdayHeading and DatePickerCell; confirm returns draft value, preserves other field. Missing/reversed dates disable Apply; no search operators. Modal dismiss cancels edits. No interval-details modal or double-tap detail gesture.

### 4.6 Components and motion

Reuse the existing families; see actual hierarchy in DESIGN_HANDOFF. ActivityChart composes GlassCard, FinancialMetric, ChartAxis, ChartBar, ChartSelectionIndicator and ChartLegend. The chart/list data and dimensions are parameters, not separate Flutter widget types. ScrollList uses shared ListContent and ListRow with CategorySwatch; list viewport is shared across both phones. PeriodSelector extends the centered range variant only; DateRangeModal nests its controls in GlassModalShell.Content.

Proposed motion: scope drilldown/back and period change 180ms ease-out; selection 120ms ease-out; zoom settle 160ms; rotate 250ms ease-in-out; date modal 180ms dissolve. Pan follows gesture. Reduced motion 0–100ms with no spatial transitions; harmonise timing with shared app motion tokens during implementation. No live Figma transition wiring verified.

### 4.7 Acceptance and implementation gates

Static audit: 112 final screens, 368 row instances, matching displayed totals and segment sums across all reference configurations, 8 date modal variants inherit shell slot, no detected final screen/chart overflow, 52 landscape back targets corrected, centred chevrons 44×44, 26 bar variants receive contrast outlines. Sampled chart text contrast 10.18:1 Midnight, 8.26:1 Daylight; these are estimates on neutral chart surface, not certification. Home/Breakdown source variants remain unchanged.

Runtime: test 44pt/48dp accessible touch targets (including modal close, non-overlapping date controls), dynamic text reflow, screen-reader labels and selected states, accessible interval stepping, non-colour category readouts, reduced motion, actual compositing and device safe areas. Dense bar selection must not depend on overlapping individual touch targets. Verify calendar presets, cancellation, DST, partial intervals, short/long history, empty/zero/mixed-sign/refund states, large values, offline data, axis rescaling, gesture conflicts, preserved scope/date on rotation and back navigation, list clipping and fade at end. Test Home/Breakdown regression on real devices. Continuous gestures and data calculation are Flutter work; do not claim executable prototype or full WCAG certification.

### 4.8 Design delivery

3.2 specification; 3.3 chart foundations; 3.4 time navigation; 3.5 portrait; 3.6 landscape; 3.7 date range modal; 3.8 interaction states and motion specification; 3.9 static regression/accessibility; 3.10 documentation and design handoff. No Flutter implementation until all page designs are agreed. Settings is specified in the Phase 4 section below.

---

## 5. Subscriptions

### 5.1 Summary

Show:
- confirmed monthly subscriptions;
- long-interval monthly equivalent;
- total monthly equivalent;
- renewals in next 30 / 90 days.

### 5.2 Subscription card

Show:
- name;
- last amount;
- billing interval;
- monthly equivalent;
- next expected renewal;
- renewal intent;
- reserve-plan status if enabled.

### 5.3 Subscription editing

User can:
- confirm/deny detection;
- set interval;
- set next expected date;
- set renewal intent;
- set optional reserve amount;
- stop tracking.

No forced sinking fund.

---

## 6. Search

Single field on Explorer.

When parser recognises tokens, create removable chips.

Examples:

```text
coffee last 6 months
→ [Coffee] [Last 6 months]

fun over £50
→ [Fun] [Amount > £50]
```

Never hide the interpreted query.

---

## 7. Empty / edge states

### No transactions yet
Explain sync requirement and show one clear action.

### Unclassified transactions
Show "Needs review" count, but do not block the dashboard.

### Target = £0
Do not divide by zero.
Show actual amount and "No target set."

### Negative category actual from refunds
Allow it; label clearly.

### Huge runover
Virtualise.

### Offline
Continue to show all local data with last sync timestamp.

---

## 8. Motion

Minimal.
- allocation drag updates numbers live;
- runover can add rows without celebratory/confetti animation;
- no pulsing red alarms;
- respect reduced-motion preference.

---

## Settings — phase 4 agreed design

Seven views: landing plus Account & syncing, Appearance, Categories, Budget preferences, Accessibility & feedback, and Privacy & data. Fixed shared navigation; scrollable subpage content; back returns to Settings. Both Midnight and Daylight, Pixel 9a and iPhone 15 Pro. Controls retain stable descriptions and dimensions on selection; text reflows for accessibility.

### Account & syncing
Connected, never connected, manually disconnected, expired authorisation, importing and sync failure. Show last successful sync, automatic sync preference, manual sync and disconnect. External Monzo authorisation and immediate initial history import; no in-app credential collection. Disconnect retains local history and preferences. Disable unavailable actions. Sync scheduling and secure token renewal remain architecture gates; see MONZO_INTEGRATION.

### Appearance
Midnight / Daylight / System. Four lighting modes: Follow the day (solar azimuth/elevation using coarse location/local time, diffuse night backlighting), Randomised (stable seed, reflections along perimeter only), Fixed (proposed upper-left), Matte (no directional reflection, increased surface opacity, uniform readable edges and category fills). Randomised is the existing default. No intensity/angle sliders. Live preview uses existing ring and progress card. Matte is independent of theme, not a duplicate screen family; contrast remains independent.

### Categories
Bank categories remain authoritative; map whole categories to Living, Fun or Saving, or Unassigned. Four wrapping PillGroup drop zones, pool last; drag between any zones or select then choose a zone as keyboard/accessibility alternative. Changes save automatically, apply to historical and future records, and do not edit monthly budget targets. No chevrons, per-category edit modal or local category creation. Existing merchant/transaction classification rules are not exposed in this screen; reconcile older specification separately.

### Budget preferences
Independently configurable monthly budget value and allocation ratios. Reuse the complete Home AllocationEditor for ratios, including its labels, drag handles and locks. Each field has Default and inclusive Date range, own Apply, and separate month selector. Single-month editing is on Home (past/present/future); each field is persisted independently. Default seeds future periods; existing historical values must not be silently changed. Bulk range explicitly replaces only the selected field in its range, with affected count and confirmation for overrides (proposed). Never replace the other field. Income remains separate from the intentionally configured budget value. Existing MONEY_MODEL income-plus-adjustment formula needs a defined migration/override precedence before runtime implementation.

Monthly start day: shared calendar popup in recurring-day mode, numbers 1–31 only; selected day clamped to last day in short months. Separate month-range picker uses month/year selection. No dropdown for start day. Recommended period rule: preserve closed historical periods, apply changes prospectively at a non-overlapping boundary; exact transition/migration and labeling must be decided in money model before Flutter.

### Accessibility & feedback
Motion System / Full / Reduced; haptic feedback switch; contrast System / Standard / Enhanced with existing BudgetProgressCard preview. Stable descriptive text; no layout jump from selection. Respect OS text scaling and screen-reader support. Reduced motion and enhanced contrast must work with every material mode. Runtime contrast and haptic behaviour not proven in Figma.

### Privacy & data
Biometric lock uses native device authentication. Export transaction history, budgets, mappings (CSV/JSON proposed), device share sheet. Delete imported transactions (retain preferences; sync may reimport) or reset all data including connection and preferences; explicit confirmation using DELETE or RESET. No in-app storage credentials; secure token storage. Authentication, export and deletion are runtime actions; broker retention/revocation still depends on architecture.

### Static and runtime acceptance

Shared navigation, buttons, control surfaces, segmented controls, calendar cells, grid base, PillGroup, category filter pills, GlassCard and GlassModalShell. Settings-specific shared switch and navigation row masters. Four device/theme configurations × seven canonical views = 28. Modal and state board has 14 themed modal specimens and eight connection-state cards. No live drag-and-drop, OAuth, biometric, export, deletion, or state persistence verified in Figma. Test actual accessibility, text scaling, touch regions, scroll safe areas, drag alternatives and material contrast at implementation.
