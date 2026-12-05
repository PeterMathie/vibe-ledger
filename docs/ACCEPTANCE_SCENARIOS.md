# Acceptance Scenarios

Normative examples for fixture-driven automated tests, revised 5 December 2026. Assume GBP, £3,000 of actual Income and ratios Living 50%, Fun 20%, Saving 30% unless stated otherwise. Amounts are signed from the bank perspective; actual expenditure is minus their sum. Source categories are authoritative. No individual transaction editing.

## A. Ordinary activity
- A1 Coffee: −£4.20 mapped to Fun → Fun actual £4.20; day heatmap £4.20.
- A2 Rent: −£900 mapped to Living → Living actual £900.
- A3 Two purchases in distinct categories aggregate by current mapping. No splits or local merchant/type override.
- A4 Re-map a category: all matching historical and new records change group, including chart and list; underlying records and income unchanged.

## B. Saving
- B1 −£200 to a bank category mapped to Saving → Saving actual £200; no heatmap spend.
- B2 Same for any source-labelled Saving category; do not infer transfer intent.
- B3 +£6,000 in a Saving category → Saving actual −£6,000, empty fill, remaining target £6,900; budget unchanged.
- B4 −£900 and +£900 Saving in same period → actual £0, target £900, 0%.
- B5 −£900 and +£5,000 Saving → actual −£4,100; no separate gross contribution target.
- B6 −£600 Saving and +£1,000 Saving → actual −£400.

## C. Transfers and unassigned
- C1 A −£500 transfer categorised Doesn't count and left unassigned → ignored by budgets/default visualisations; raw record retained.
- C2 Transfer categorised in a mapped category follows that category. If corrected in Monzo, sync updates the historical result; no app-owned transfer rule.
- C3 Missing source category or unassigned category → ignored. Assign entire existing source category later → history appears. Unassign again → history disappears from financial aggregates, neutral pill.
- C4 Assignment generates a two-colour fade; stable between assignments; move or reassign generates a new pair; unassign removes it. All history uses current fade. No manual colour editor.

## D. Income
- D1 +£3,000 in source Income → budget £3,000, targets £1,500 / £600 / £900 (Living / Fun / Saving).
- D2 +£6,000 in source Saving category does not affect income; if source assigns Income instead, it does.
- D3 +£100 refund categorised Income → budget £3,100; targets £1,550 / £620 / £930.
- D4 Two salary receipts in one period → both count; adjacent period without income has budget £0, no projected budget.
- D5 Negative net Income: retain actual signed income. Proposed edge policy is nonnegative target base; confirm before implementing and test explicitly.
- D6 Rounding targets in integer minor units: deterministic remainder assignment, totals equal allocation base exactly. No mixing currencies.

## E. Refunds and reimbursements
- E1 −£100 and +£100 Shopping → net £0, no linking.
- E2 −£80 and +£40 Eating out → net £40.
- E3 £250 refund against £100 Fun purchases → net −£150, target £600, −25%, empty fill, £750 remaining.
- E4 Cross-period refund affects its source period, not original purchase period. Income-labelled credits affect budget regardless of origin.

## F. Read-only integrity
- F1 No app control to change transaction category/type/scope, split or create bank/merchant rules.
- F2 Changing an entire category's mapping changes all relevant historical results without editing source records.
- F3 Excluded/unassigned source records remain in local encrypted storage; no default financial list or total includes them. Income reserved and not counted twice.

## G. Progress/runover
- G1 £300 / £600 = 50%; £300 remaining.
- G2 £684 / £600 = 114%; first row full, second 14%, £84 over.
- G3 £1,430 / £600 = 238.33…%; two full rows and fractional third.
- G4 £100,000 / £600 = 166 full lengths + two-thirds; proportional extent with virtualised rendering.
- G5 Zero target with +£500 actual: ∞%, full finite bar; no infinite rows.
- G6 Zero target with −£100 actual: −∞%, empty bar. Both zero: —, empty bar.
- G7 Negative actual with positive target: signed utilisation and remaining, empty fill, no data clamp.

## H. Heat map
- H1 No net Living/Fun activity: neutral.
- H2 Positive spend below allowance: green, continuous intensity.
- H3 Exactly allowance: darkest green.
- H4 Above allowance: red, capped at full spendable budget.
- H5 Only Saving/Income/unassigned: neutral. Net negative Living/Fun day: neutral fill, show signed detail.
- H6 Exact local day drill-down: filtered list and summary reconcile; allowance denominator is actual days in selected budget period (not necessarily calendar month).
- H7 Zero allowance + positive net activity: over-target red without divide-by-zero.

## I. Trends
- I1 Fun scope: stacked category bars for the visible bucket intervals, no target overlay.
- I2 Single category: one series, category drill-down in place, retains range.
- I3 Overview: stack Living/Fun/Saving; signed stacks above and below zero; algebraic totals reconcile to same filters and list.
- I4 Date range, orientation and aggregation change; preserve scope and selected range on rotation; chart/summary/list all use same dataset. Partial buckets, DST, empty data, extreme values and gesture alternatives tested.
- I5 Query category/date/amount combination via parameterised SQL. No full-history transaction scan in Dart required.

## J. Search
- J1 Tesco: matching merchant/description results in scope.
- J2 fun over £50 last 6 months: visible Fun, amount and date filters.
- J3 Unknown token: do not invent meaning; visible recognised filters and explicit unsupported text.
- J4 Compound filter results and summary reconcile, and are read-only.

## K. Deferred subscriptions
If implemented later: £90 / 12 months = £7.50; $200 / 24 months = $8.33 display; no synthetic transactions. Not initial four-screen release gate.

## L. Historical ratios and periods
- L1 Home past-period edit modifies only that period.
- L2 Home current-period edit modifies current and every future period, overwriting future ratios; prior periods unchanged.
- L3 Settings historical range inclusive, only selected past periods. March–June 60/20/20 then May–August 40/30/30 over 50/20/30 baseline → Jan–Feb baseline; Mar–Apr first edit; May–Aug second; Sep–Dec baseline (Living/Fun/Saving).
- L4 Ratios nonnegative and total 10,000 basis points, invalid edit rejected atomically.
- L5 Start day 31: Jan 31, Feb 28/29, Mar 31, Apr 30, May 31; no gaps, overlap or double counts.
- L6 Change start day from 1 to 25: all historic/current boundaries recalculate and transactions move as appropriate. Confirm period-key/ratio labeling; derived targets change with rebucketed income.
- L7 Future period budget is £0 without income.

## M. Synchronisation
- M1 Repeated import of same source ID is idempotent.
- M2 Updated bank amount/category/time replaces local source record and recomputes history.
- M3 Sync error: previous encrypted records remain available, last success visible.
- M4 Disconnect: remove credentials, retain data and preferences. Reconnect respects initial-history availability. No bank writes, broker or secret embedded in binary.
- M5 Partial history does not mark absent records deleted; completeness and limits are honest. Validate actual Monzo categories and OAuth on supported test account before live release.

## N. Security and lifecycle
- N1 Database and journals unreadable as plaintext; installation-unique random 256-bit key protected by native secure storage.
- N2 Native biometric or device PIN/passcode required before access to key/data, not merely UI lock. No disable setting. Lock on background; obscure app switcher; verify both Android and iOS.
- N3 Offline charts work after successful authentication; no network requests other than permitted Monzo access/auth; no cloud backup, financial telemetry, sensitive logs/crash data.
- N4 Versioned encryption adapter: test schema/encryption migration, interruption/recovery and old-key handling without plaintext files.
- N5 Explicit export warning for plaintext/share; delete imported history retains mappings/ratios, subsequent sync may reimport. Reset removes data, keys and credentials.
- N6 Security claims limited to tested capabilities; no guarantee against compromised unlocked OS.

## O. Design and accessibility
- O1 Four primary pages use inherited tokens/components, both themes and device sizes.
- O2 Settings ratio editor has empty centre, no lock or money labels; Home shows income-derived amounts. Category pills reflect current assignment gradients.
- O3 Auth cannot be disabled in Settings. System text scaling, screen readers, reduced motion, actual contrast, touch targets and drag alternatives work on device.
- O4 Follow the day / Randomised / Fixed / Matte lighting works without sensitive location transmission; chart renderer only receives prepared values.
