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

### 4.1 Filter bar

Controls:
- period: 3 / 6 / 12 / 24 months / custom;
- super-category multiselect;
- category selector;
- include excluded toggle (advanced; default off).

### 4.2 Chart rules

One super-category:
- stacked bar per month;
- stack = categories;
- target overlay for each month.

Multiple super-categories:
- grouped stacked bars.

One category:
- single series per month.

Tap chart segment:
- open Explorer with exact filters.

### 4.3 Detail panel

Selecting a month displays:
- actual;
- target where relevant;
- over/under;
- category composition;
- matching transactions.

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
