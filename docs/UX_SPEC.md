# UX Specification

> **Current design reference:** [Home & Breakdown design handoff](DESIGN_HANDOFF.md) records the approved Figma designs and shared component contracts. Where older Home, Explorer or Search proposals below conflict with the handoff, the handoff takes precedence for those pages. The financial insight engine in §2.6 remains applicable. Trends and Settings designs are not yet signed off.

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

Status: Phase 3.2 — agreed functional and visual direction; Figma material studies, screen design and implementation acceptance remain pending. Follow the shared component and money-model contracts in [DESIGN_HANDOFF.md](DESIGN_HANDOFF.md). This section replaces the previous monthly budget comparison design.

### 4.1 Purpose and scope

Trends is a graph-first historical financial explorer, not a second budgeting dashboard. Home answers whether the user is on track; Breakdown explains expenditure within a budget period; Trends explores financial activity over arbitrary historical time ranges.

- Four primary scopes: Overview, Living, Fun and Saving; single selection, using the existing SegmentedControl.
- Overview: one stacked bar per time interval, with Living, Fun and Saving as the three series; the list underneath displays those three supercategories.
- Supercategory: stacked bars of its constituent bank categories; the list underneath displays those categories.
- Individual category: one category-coloured series; the list underneath displays matching read-only transactions grouped by date.
- Tapping a supercategory list row selects that scope; tapping a category row isolates that category. Back returns to the parent scope. Transaction rows do not introduce another drilldown level.
- Preserve the visible date range, zoom and horizontal position when switching scopes or categories; rescale only the vertical axis as needed. Returning to the parent restores its list context.
- No permanent Categories/Transactions toggle, separate transactions tab, budget target overlay, over/under indicator or budget progress card.
- Use the existing category assignments and shared financial model; no individual transaction editing or recategorisation.

### 4.2 Portrait composition

Use the approved Midnight and Daylight materials, typography, safe areas and spacing. Reference devices: Pixel 9a (412 × 925) and iPhone 15 Pro (393 × 852). Adapt to available width and text scaling.

In order: Trends title and expand action; four-way scope selector; date presets (1W, 1M, 1Y, Custom); visible date range and previous/next controls; dominant chart with scoped period total, aggregation label and axes; contextual list; existing fixed NavigationBar.

The chart card, plot area and lower list viewport retain the same position and dimensions across all portrait drilldown levels. Category selection changes data and the back/category label within the existing chart header, not its height. Reuse FinancialMetric, GlassCard, CategoryList, TransactionList, ListRow, CategorySwatch and ScrollList. The list reflects the current visible range and scope, updates on navigation, scrolls independently and uses the existing bottom alpha fade only when content remains below. Do not introduce a new list styling system.

### 4.3 Time navigation and zoom

Default: Overview, one month ending today. 1W, 1M and 1Y snap to the corresponding visible range; Custom opens a date-range modal. The active preset reflects the actual range; intermediate snapped ranges need not select a preset. Display the actual date/time bounds, not just a preset label.

- Pinch scales time continuously during the gesture and snaps smoothly on release to the nearest supported range. Preserve the time under the gesture centre as far as the history bounds permit.
- Horizontal drag pans continuously through historical time at the current zoom level. Previous/next controls shift by the visible period, with normal bounds handling.
- Single tap on a bar zooms into its represented interval. Where that interval is not a supported viewport size, use the smallest supported range that contains it; focus the interval. Never zoom below six hours.
- Double tap opens contextual detail for the exact bar interval and current scope, without first triggering single-tap zoom. Flutter must disambiguate these gestures; at minimum zoom, double tap still works.
- Minimum visible range: six hours (not six hours per bar). Maximum: all available transaction history; no arbitrary year limit. Where available history is shorter than six hours, show the six-hour minimum with appropriate empty space.
- Zoom and category navigation are independent. Changing orientation preserves the time window and selected category.
- Bar width is a soft visual preference, not a hard fixed value. Aim for about 12–16 visible bars in portrait and 24–31 in landscape; exceptions are acceptable when a natural interval is more useful.

Initial snap and aggregation schedule (to verify visually in phases 3.3–3.4; calendar lengths, partial bins and device width may change counts):

| Visible range | Portrait interval | Landscape interval |
| --- | --- | --- |
| 6 hours | 30 minutes | 15 minutes |
| 12 hours | 1 hour | 30 minutes |
| 1 day | 2 hours | 1 hour |
| 3 days | 6 hours | 3 hours |
| 7 days | 12 hours | 6 hours |
| 1 month | 2 days | 1 day |
| 3 months | 1 week | approximately 3–4 days |
| 6 months | 2 weeks | 1 week |
| 1 year | 1 month | approximately half a month |
| 18 months | 1 month | natural finer interval where useful |
| 2 years | 2 months | 1 month |
| 3 years (36 months) | 1 quarter | approximately 6 weeks |
| 5 years | 6 months | 1 quarter |
| 10 years | 1 year | 6 months |
| Beyond 10 years / all time | Adaptive | Adaptive, finer than portrait where useful |

Natural calendar intervals take precedence over exact bar counts. The 18-month portrait exception of 18 monthly bars is acceptable. Long-history zoom steps expand progressively rather than adding exactly one year indefinitely. Custom ranges can have any valid date bounds and initially retain the exact range instead of snapping; choose aggregation to suit available plot width. A subsequent pinch can return to the normal snap sequence.

Use timestamp-aware buckets, including partial first/last buckets if needed; assign each included transaction to exactly one non-overlapping interval. Calendar days, months and years use the user's display timezone and actual calendar boundaries, including daylight-saving transitions. Do not silently treat all months as 30 days. Exact bin boundaries, gesture thresholds, long-history stepping and orientation-specific intermediate aggregation are implementation details to refine in phase 3.4, not rigid visual requirements.

### 4.4 Chart material and axes

The bars are the visual highlight, analogous to the Home allocation ring. Build on GlassSurface, GlassLighting and EdgeHighlights, with category-bound colour and the existing lighting modes (randomised stable seed, fixed, environmental and off). Do not invent a separate lighting system.

- Bright refractive edges, translucent coloured interior, gradual colour variation and restrained coloured glow. Midnight should feel illuminated; Daylight needs sufficient saturation and edge definition against its light background. Exact gradient stops and glow intensity to be approved in Figma.
- Small horizontal gaps: approximately 80% bar width and 20% gap. No gap between segments of a stacked bar. Subtle rounding on outer edges only; maintain a precise silhouette and height. Glow must not merge adjacent bars or distort the data.
- Use existing category and supercategory colour tokens, shared swatches and stable series order. Neutral, understated horizontal gridlines span the plot. X-axis labels reflect actual time boundaries and adapt to width/aggregation.
- Y-axis dynamically scales to the visible data. Use the tallest positive stack and deepest negative stack, not the largest individual segment or the entire history. Include zero. For positive-only data start at zero. Refunds and other applicable negative activity extend below zero; positive and negative stacks are separate, not incorrectly netted into a single visual height.
- Aim for about four to six evenly spaced grid intervals. Choose human-friendly steps from 1, 2, 2.5, 5 × powers of ten, preferring whole currency units (minimum £1 for GBP), e.g. £1, £2, £5, £10, £20, £25, £50, £100, £200, £500. Never choose arbitrary steps such as £56.50. Round outer bounds outward to multiples of the selected step; add headroom when needed. Use whole-pound axis labels without needless decimals, retaining exact amounts in summaries and detail.
- Example: a maximum of £237 can use £50 grid intervals and an upper bound of £250; a maximum of £860 can use £200 and £1,000. Empty/zero-only data must retain a usable nonzero axis and honest empty-state messaging.
- Animate vertical axis and bar rescaling smoothly. During pan, use a small stability tolerance to avoid constant axis changes, but never clip a visible stack. Reduced motion uses immediate or simplified transitions. Exact hysteresis and animation timing to be confirmed visually.

### 4.5 Landscape and full-screen exploration

Both physical landscape rotation and the expand action should enter a graph-dominant layout. Use the existing Button family for expansion/back/close; final glyph to be decided in the visual study (directional expand icon preferred).

- Hide the bottom navigation bar in the full-screen landscape layout; preserve scope, time presets, date range controls and chart header in compact form.
- Use extra horizontal space for finer time aggregation and more bars, not merely thicker bars. Preserve the same visible time window, category and zoom level on entry and exit.
- Replace the vertical supercategory/category list with a compact wrapping, tappable legend (flexbox-style PillGroup, shared swatches and controls). Bound the legend height and allow scrolling if needed; it must not displace the graph. Tapping a legend item drills down exactly like the portrait list.
- Individual category and contextual transaction details retain the existing vertical TransactionList styling; in landscape prioritise graph space, make any transaction viewport compact/scrollable, and use the detail modal for more room. Do not use transaction pills. Final placement/available height to be tested in phase 3.6.
- Respect device safe areas and accessible layout in both orientations. No changes to other pages' orientation behaviour are implied.

### 4.6 Custom range and detail modals

Custom date range: centred content-sized GlassModalShell with title, close action, From and To date InputField instances and Apply range Button. Reuse the existing Breakdown day/month/year picker, DatePartSelector, CalendarGridBase, WeekdayHeading and DatePickerCell. Do not duplicate picker components or introduce a new calendar visual language. Selecting either field opens the existing picker; confirm returns to the parent with that draft value. Apply commits valid dates and updates chart and list together; dismissing the range modal cancels unapplied changes. No Before/After/Between/On operators or unrelated search criteria. Invalid/reversed or missing dates disable Apply. Date-only ranges include the whole final selected day, using an exclusive next-day boundary internally; pinch and pan provide sub-day exploration. Preserve the other date while editing one field.

Bar detail: double tap a bar (or use an accessible equivalent) opens the shared glass modal, labelled with the exact represented time interval, scope and amount. The contents reflect the clicked bar's interval, not the entire viewport:

| Current scope | Detail contents |
| --- | --- |
| Overview | Matching transactions grouped by supercategory |
| Living / Fun / Saving | Matching transactions grouped by constituent category |
| Individual category | Matching individual transactions |

Use shared CategoryList/TransactionList, ListRow, FinancialMetric, ScrollList and GlassModalShell compositions as appropriate; preserve read-only rows, signed amounts, category swatches and overflow behaviour. No separate permanent transaction mode. Closing the modal restores the unchanged chart state. Empty intervals show an honest no-transactions state.

### 4.7 Financial aggregation and data integrity

Use existing financial definitions, transaction identity and bank category assignments from the approved Home/Breakdown handoff and underlying money model. Living/Fun reflect net included spending, refunds reduce expenditure; Saving uses gross included contributions for the primary saving series (withdrawals are not income, net saving movement is secondary). Transfers are neutral. The Overview total combines the three primary series on the same basis, without treating saving as consumption. Label the scope and metric clearly.

Calculate bar segments, visible-range total and list rows from the same scoped/time-filtered dataset. Sum in integer minor units; do not round before aggregation. If positive and negative values are stacked separately, their algebraic sum must reconcile with the total and matching list. Distinguish excluded/neutral records clearly in detail if displayed and never silently add them to included totals. Retain the legacy include-excluded default-off policy; whether to expose an advanced control in Trends is deferred rather than adding an unapproved control to the primary layout. Respect local/offline data and existing sync semantics. No invented financial data; Figma examples are illustrative.

### 4.8 Component-first implementation plan

Reuse or extend the current 55-family design system before creating new families. Preserve approved Home and Breakdown appearance, master identities and overrides. Use existing tokens and variants; parameterise Flutter widgets instead of replicating every static Figma variant.

| Component / family | Approach |
| --- | --- |
| NavigationBar, typography, backgrounds, palette | Reuse |
| SegmentedControl, SelectionPill, Button | Reuse; extend only for needed time/expand/back states |
| PeriodSelector | Extend for arbitrary range labels and navigation |
| GlassCard, FinancialMetric | Reuse chart container and scoped totals |
| GlassSurface, GlassLighting, EdgeHighlights | Extend bar geometry/material using existing lighting contract |
| CategorySwatch, CategoryList, TransactionList, ListRow, ScrollList, EdgeFadeMask | Reuse |
| PillGroup | Reuse wrapping landscape legend; compact item variant only if necessary |
| GlassModalShell, InputField, DatePartSelector, CalendarGridBase, WeekdayHeading, DatePickerCell | Reuse for range and detail modals |
| ActivityChart, ChartAxis, ChartBar, ChartSelectionIndicator | Candidate new chart-specific families only where existing primitives cannot express the required structure; validate in phase 3.3 |

The component catalogue will record actual dependencies after design. Every review board follows the shared title, short description and labelled-example style.

### 4.9 Accessibility, motion and acceptance

- Provide discoverable non-gesture alternatives for zoom, pan and opening bar details, including single-action accessible controls/semantics. Do not rely solely on double tap, pinch or colour. Make each bar's interval, total and composition available to assistive technology.
- Reuse the existing accessibility contrast, reduced-motion and haptic settings. Preserve 44 × 44 logical px targets for ordinary controls; densely packed chart bars may be narrower, so provide accessible interval stepping/selection and details without ambiguous overlapping touch regions. Verify on both devices and orientations.
- Test empty history, no activity in a bucket, refunds, mixed-sign stacks, large amounts, zero totals, missing categories, offline data, date range validation, partial intervals, daylight-saving transitions, and custom/all-time ranges.
- Verify consistent chart geometry across portrait scopes, exact date retention during drilldown and rotation, finer landscape aggregation, six-hour floor, adaptive long history, natural axis values, no clipped stacks and correct total reconciliation.
- Verify tap vs double tap disambiguation, zoom anchoring, snapping, pan, date presets, picker return/apply/cancel, back navigation and contextual modal contents. Test scrolling/overflow fades and list reuse.
- Figma documents representative states and structural interactions; continuous gesture behaviour, dynamic aggregation, axis scaling, accessibility semantics and real-device testing are Flutter acceptance gates.

### 4.10 Design delivery sequence

3.1 component reuse plan; 3.2 this specification; 3.3 chart material and foundations; 3.4 time navigation and axis states; 3.5 portrait screens; 3.6 landscape screens; 3.7 range and detail modals; 3.8 interactions and motion; 3.9 regression/accessibility; 3.10 documentation and design sign-off. No Flutter implementation until all app page designs are agreed.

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
