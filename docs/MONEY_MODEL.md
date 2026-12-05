# Money Model

Normative — decisions agreed 5 December 2026. This supersedes the former event-type, classification-engine and manual-budget model.

## 1. Source of truth and scope

Vibe Ledger is read-only with respect to Monzo. Store signed integer minor units, source currency, source transaction ID, timestamp and the authoritative Monzo category. A later Monzo update reconciles the local record; never rewrite the bank amount or category locally. No per-transaction type, category override, split, merchant rule, refund linking or exclusion flag.

The user maps whole bank categories to Living, Fun, Saving or Unassigned. Missing/uncategorised and “Doesn't count” categories remain unassigned unless mapped. Unassigned records remain stored but do not appear in budget or default financial visualisations. Income is a reserved source category, not a fourth allocation: its net receipts determine the budget. Do not count Income again as Living, Fun or Saving. Correct individual bank categories in Monzo and resync.

## 2. Signed cash-flow calculations

For a period P and currency C, select all eligible source records in the half-open interval [start, next_start). Never sum different currencies without an explicitly defined conversion policy.

- Income I = SUM(signed amount of source Income category).
- Budget = I, automatically derived, never manually editable. If no income, budget is zero; no projection or previous-month substitution.
- Proposed negative-income edge handling: preserve the signed income figure and use max(I, 0) for allocation targets; explicitly verify this edge policy before implementation.
- For each assigned category, net expenditure = -SUM(signed amount). The supercategory actual is the sum of its categories. All three supercategories use this same formula.
- Outgoing amount increases actual; incoming amount decreases actual. Negative actual is valid. Do not infer whether a payment is a refund, reimbursement, savings withdrawal or transfer.
- Target = nonnegative budget for targets × ratio. Ratios total exactly 10,000 basis points. Use integer minor units with deterministic remainder allocation so targets sum to budget (rounding algorithm is an implementation decision; test it).
- Remaining = target − actual. Total allocation use = Living actual + Fun actual + Saving actual; only Living + Fun is net consumption/spend for the heatmap.
- A refund categorised as Income increases income and targets. A refund categorised as Shopping offsets Shopping. No linking or special cross-period attribution: use the source timestamp and category.
- £80 restaurant debit and £40 credit in Eating out = £40 net expenditure. £100 Shopping debit and £100 Shopping credit = £0 net. £600 Saving debit and £1,000 Saving credit = −£400 Saving actual.
- Transfers assigned to an ordinary mapped category count according to that mapping; transfers categorised as Doesn't count/unassigned have no effect. Never infer a transfer type.

## 3. Budget periods

A single recurring start day d (1–31) applies to all data, historical/current/future. For each calendar month M, start(M) is local date min(d, daysInMonth(M)). The period is [start(M), start(M+1)); end date shown to users is the day before next start. Short months use the closest preceding valid day without changing d. Leap years are supported. Use consistent local calendar dates/timezone and DST-safe boundaries.

Changing d recalculates all period boundaries, totals and targets retrospectively: transactions may move between adjacent periods. No frozen historical transaction allocation. Implementation proposal: identify ratio periods by the year/month of the start boundary, retaining their ratio values when d changes; confirm this labeling/key choice during implementation. No gaps or overlaps.

## 4. Allocation rules

Only percentages are editable. Store one effective ratio schedule, keyed by budget period, with a default initial allocation (illustrative Living 50%, Fun 20%, Saving 30%). All edits replace ratios, not income or transaction data.

- Home historical period: overwrite just that period.
- Home current period: overwrite current and all future periods, including previously specified future ratios. Earlier periods remain untouched.
- Settings: inclusive historical period range only; overwrite ratios for each selected period, current/future unchanged.
- Most recent edit wins wherever ranges overlap. No competing precedence hierarchy. Validate nonnegative ratios totaling 100% atomically.
- Future periods inherit the effective current/future schedule; future budget is zero until actual income arrives.

## 5. Progress and visualisation

For positive target T, utilisation = actual / T. Print true signed values; clamp negative fill to empty, not the underlying actual. Remaining can exceed target. Over-target values wrap as specified in UX. When T=0 and actual>0 show ∞% and full bar (not infinitely many runover rows); when actual<0 show −∞% and empty bar; when both zero show — and empty bar. Never divide by zero. Negative net Living/Fun day activity is not a spending spike; use neutral heatmap fill and signed detail (implementation choice consistent with negative-bar rule). Trends support positive and negative stacks and exact reconciled net totals.

## 6. Retrospective presentation

Mapping changes immediately reaggregate every historical and future transaction in that source category; income and ratios unaffected. Generate a two-colour fade when assigning a category to a supercategory. Persist the current pair until moved, generate a new pair on reassignment (including reassigning from Unassigned); unassigned is neutral. No colour editing or historical palette tracking. All views, including history, use current mapping and current fade.

## 7. Invariants

- Monzo is authoritative for individual records; idempotent upsert by source identity; no bank writes.
- Same filtered source dataset and signed arithmetic reconcile charts, totals and transaction lists.
- Income category alone defines budget; no manual budget, estimated income or frozen target amounts.
- Ratio edits follow scope rules; period boundaries globally recompute; no double-counted transactions.
- Local only, encrypted at rest; see AGENTS.md and DATA_MODEL.md.
- Unit/integration tests cover all normative acceptance scenarios. SQL performs bulk filtering and aggregation; lightweight domain rules remain independent of provider and widgets.
