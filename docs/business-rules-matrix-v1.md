# Business Rules Matrix v1

## 1. Car Liquidation

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| CL-01 | Create liquidation draft | User requests liquidation for a sold car | car operation, acquisition, expenses, sale, ownership snapshot | Create liquidation with status `draft` | Car must belong to shared structure; acquisition must exist; sale must exist | Draft liquidation record | Sale may exist before collection; payout still gated separately |
| CL-02 | Gross result | Draft or recalculation | sale price, real acquisition cost | `gross_result = sale_price - real_acquisition_cost` | Both values required; amounts must be numeric | gross result | Internal `+500` excluded |
| CL-03 | Total expenses | Draft or recalculation | approved eligible expenses | `total_expenses = sum(eligible expenses)` | Only approved expenses included; must belong to same car operation | total expenses | Unapproved expenses excluded |
| CL-04 | Net result | Draft or recalculation | gross result, total expenses | `net_result = sale_price - real_acquisition_cost - total_expenses` | Same as above | net result | Basis is economic, not fiscal normalization |
| CL-05 | Confirm liquidation | User confirms final liquidation | full draft, snapshot, validations passed | Lock calculation inputs and persist version | Sale required; ownership percentages must total 100%; all known expenses confirmed by operator | Confirmed liquidation | Confirmation does not imply payout approval |
| CL-06 | Draft with incomplete data | User saves incomplete work | partial data | Allow save as `draft` only | Missing sale or missing acquisition blocks confirmation | Draft liquidation | Used for work in progress |

## 2. +500 Internal Markup

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| MK-01 | Internal markup registration | Car enters shared structure | real acquisition cost, markup amount, transfer date | `internal_transfer_value = real_acquisition_cost + markup_amount` | Markup required; default v1 markup = 500 | internal transfer value | Markup is operational/control only |
| MK-02 | Profit exclusion | Any liquidation calculation | real acquisition cost, internal transfer value | Use only real acquisition cost in liquidation | None beyond acquisition completeness | liquidation uses real cost only | `+500` never enters gross result, net result, or investor allocation |
| MK-03 | Visibility rule | Detail/report generation | stored markup fields | Show real cost, markup, internal transfer value separately | Fields must be labeled clearly | audit/control visibility | No economic effect in v1 |

## 3. Positive Result Distribution

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| PD-01 | Positive result split | `net_result > 0` on calculation | net result | `structure_share = 10% * net_result` | net result must be positive | structure share | Interpretation used: 10/45/45 applied directly to original net result |
| PD-02 | Andres share | `net_result > 0` | net result | `andres_share = 45% * net_result` | same | Andres share | Same basis as above |
| PD-03 | Investor share | `net_result > 0` | net result | `investor_share = 45% * net_result` | same | investor pool | Total 100% of net result |
| PD-04 | Investor allocation | investor share exists | investor share, snapshot percentages | `allocation_i = investor_share * pct_i` | Percentages must total 100% within rounding tolerance | investor allocations by investor | Store percentage used per investor |
| PD-05 | Rounding | allocation posting | calculated allocations | Round each final amount to 2 decimals | Sum of rounded allocations must equal rounded investor share | posted allocations | Residual cents assigned to largest investor allocation |

## 4. Negative Result Distribution

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| ND-01 | Loss detection | `net_result < 0` | net result | Switch to loss rule | net result must be negative | loss-mode liquidation | Zero result treated separately |
| ND-02 | Structure on loss | `net_result < 0` | net result | `structure_share = 0` | none | structure share = 0 | Default v1 rule |
| ND-03 | Andres on loss | `net_result < 0` | net result | `andres_share = 0` | none | Andres share = 0 | Default v1 rule |
| ND-04 | Investor loss allocation | `net_result < 0` | net result, snapshot percentages | `investor_share = net_result`; `allocation_i = investor_share * pct_i` | Percentages must total 100% | negative investor allocations | This is a major owner confirmation item |
| ND-05 | Zero result | `net_result = 0` | net result | all shares = 0 | none | zero allocations | No payout |

## 5. Investor Snapshot Rule

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| IS-01 | Car liquidation snapshot | Liquidation confirmation | liquidation confirmation date, ownership history | Use ownership percentages effective on liquidation confirmation date | Snapshot must exist; total = 100% | snapshot date used, percentages used | v1 default |
| IS-02 | Fallback if no exact dated row | Snapshot lookup | confirmation date, snapshot records | Use active range containing date | Effective ranges must not overlap | resolved snapshot | If no active range exists, confirmation blocked |
| IS-03 | Manual override | Exceptional processing | manual percentages, reason, approver | Allow override only if flagged and justified | Reason mandatory; audit mandatory; totals = 100% | manual snapshot allocation | Use only for legacy reconciliation or contractual exception |
| IS-04 | Snapshot immutability after confirmation | Ownership later changes | existing confirmed liquidation | Confirmed liquidation keeps original stored percentages | none | stable historical allocation | Reopening required to change it |

## 6. HVNH Monthly Return Allocation

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| HV-01 | Create monthly HVNH period | Monthly return recorded | source, period start/end, gross amount | Create monthly return period | Amount required; period unique per source | HVNH period record | Separate engine from car liquidation |
| HV-02 | Snapshot date for HVNH | Allocation run | period end date, ownership history | Use ownership percentages effective on last calendar day of the month | Snapshot must exist; total = 100% | snapshot date used | v1 default |
| HV-03 | Monthly allocation | Monthly return calculation | gross monthly amount, percentages | `allocation_i = monthly_amount * pct_i` | Same as above | investor allocations | Rounded to 2 decimals with residual adjustment rule |
| HV-04 | Manual override | Exceptional processing | manual percentages, reason | Allowed only with audited override | reason mandatory | overridden allocations | Same exception discipline as car liquidation |

## 7. Sale Collection Gate

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| SC-01 | Calculate liquidation | Sale recorded | sale, acquisition, expenses | Liquidation may be calculated once sale exists | Sale data required | liquidation draft | Full collection not required for calculation |
| SC-02 | Approve payout | User requests payout approval | confirmed liquidation, collection status | Payout approval allowed only when sale is fully collected | `collection_status = fully_collected` | payout status `approved` | v1 default |
| SC-03 | Pay payout | Payment execution | approved payout | Payment allowed only from `approved` status | must already be approved | payout status `paid` | Partial payment not in MVP unless owner later requests |
| SC-04 | Uncollected sale exception | Sale exists, collection incomplete | sale status | Keep liquidation confirmed but payout blocked | none | payout remains `calculated` | Economic result exists, cash release blocked |

## 8. Expense Handling

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| EX-01 | Eligible expense categories | Expense creation | category, amount, car operation | Allow categories: registration, ITV, plates, workshop, transport, fuel, gestoria, cleaning/detailing, accessories for sale, other direct cost | Must belong to one car operation | expense record | `other` requires note |
| EX-02 | Expense eligibility for liquidation | Liquidation calculation | expense record | Include only approved expenses linked to that car | amount required; approved = true | eligible expense set | Entry alone is not enough |
| EX-03 | Approval boundary | Expense approval | expense record | Expense becomes liquidation-eligible when approved | must have amount, date, category | approved expense | Payment itself not required in v1 |
| EX-04 | Late expense | Expense created after liquidation confirmed | expense record, liquidation status | Mark `post_liquidation = true` | must reference confirmed liquidation's car | late expense record | Does not silently change old liquidation |
| EX-05 | Post-liquidation adjustment | Late expense or correction | prior confirmed liquidation, new data | Create adjusted liquidation version and delta allocations | new version required | adjusted liquidation | Prior version remains immutable |

## 9. Liquidation Versioning

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| LV-01 | Version 1 creation | First confirmation | draft liquidation | Confirm and stamp as version 1 | all confirmation validations pass | version 1 confirmed | Base historical record |
| LV-02 | New version trigger | Any post-confirmation economic change | changed sale, acquisition, expense, snapshot override, correction | Create new liquidation version | existing confirmed version required | version 2+ | Status becomes `adjusted` for latest record lineage |
| LV-03 | Immutable prior version | New version created | prior confirmed version | Do not overwrite prior calculation inputs or outputs | none | preserved history | Prior version remains auditable |
| LV-04 | Delta calculation | New version created | prior version, new version | `delta_i = new_allocation_i - prior_allocation_i` for each share and investor allocation | same investor mapping required; if changed, compare by investor id | delta amounts | Drives supplemental payment or clawback |
| LV-05 | Adjustment payout effect | Delta exists | delta allocations | Positive delta = supplemental due; negative delta = clawback/offset due | none | payout adjustments | Settlement method remains owner policy item |

## 10. Minimum Status Models

| Rule ID | Rule Name | Trigger | Inputs | Formula / Decision Logic | Validations | Outputs | Exceptions / Notes |
|---|---|---|---|---|---|---|---|
| ST-01 | Liquidation statuses | lifecycle event | liquidation record | Allowed statuses: `draft`, `confirmed`, `adjusted` | valid transition only | current liquidation status | `adjusted` means a later version exists |
| ST-02 | Liquidation transitions | save/confirm/revise | status, action | `draft -> confirmed`; `confirmed -> adjusted` via new version | must follow rule path | valid lifecycle | No direct overwrite of confirmed |
| ST-03 | Payout statuses | payout lifecycle | allocation/payout record | Allowed statuses: `calculated`, `approved`, `paid`, `adjusted` | valid transition only | current payout status | `adjusted` used when delta exists after prior payout |
| ST-04 | Payout transitions | approval/payment/adjustment | payout status, collection status | `calculated -> approved -> paid`; any prior state may move to `adjusted` if version delta created | collection gate for approval | valid payout lifecycle | Keep MVP simple; no partial states |

## 11. Owner Confirmations Still Required Before Implementation

1. Loss policy confirmation
2. Collection gate confirmation
3. Adjustment settlement policy
4. Manual override authority
5. Expense approval policy
