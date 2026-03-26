# Functional Specification v1

## Purpose

This specification defines the financial rules that govern liquidation of used-car operations and allocation of monthly HVNH returns. It is the rulebook for the future system.

## Scope

This v1 governs:

- car operation liquidation
- investor allocation of car results
- monthly HVNH allocation
- correction and reopening logic
- minimum required business data

This v1 does not fully govern:

- tax filing
- accounting entries
- bank reconciliation
- legal contract enforcement
- advanced fiscal margin schemes beyond basic representation

## 1. Profit Formula

### 1.1 Financial base

Each car operation must distinguish between:

- Andres real acquisition cost
- internal control transfer value (`real cost + 500`)
- economic liquidation result

Only the real acquisition cost is part of the economic result.

### 1.2 Formula definitions

Gross result:

`gross_result = sale_price - real_acquisition_cost`

Total expenses:

- registration
- ITV
- plates
- workshop / repairs
- transport
- fuel
- gestoria
- cleaning / detailing
- accessories directly needed for sale
- any other direct operating cost linked to that car

`total_expenses = sum(all approved car expenses)`

Net result:

`net_result = sale_price - real_acquisition_cost - total_expenses`

### 1.3 Distribution ambiguity and resolution

There was a key ambiguity:

- Interpretation A: `10%` is taken first, then `45% / 45%` apply to the remaining `90%`
- Interpretation B: `10%`, `45%`, and `45%` all apply directly to the original net result

Approved recommended rule for v1:

- use Interpretation B

If `net_result > 0`:

- `structure_share = 10% of net_result`
- `andres_share = 45% of net_result`
- `investor_share = 45% of net_result`

### 1.4 Investor allocation

`investor_allocation_i = investor_share * investor_ownership_percentage`

### 1.5 Rounding rule

All final monetary allocations are rounded to 2 decimals at posting time.

Any rounding residual is assigned to the largest investor allocation in that liquidation.

## 2. +500 Internal Markup

### 2.1 Nature

The `+500` is not economic profit of the shared investment structure.

It is an internal control value used when Andres transfers a car into the structure.

### 2.2 Rule

The `+500` must:

- be stored
- be visible
- be auditable
- not affect car net result
- not affect investor allocation
- not affect Andres economic share in the liquidation engine

### 2.3 Economic treatment

- `economic_purchase_basis = real_acquisition_cost`
- `internal_transfer_value = real_acquisition_cost + 500`
- `markup_amount = 500`

Only `economic_purchase_basis` enters the profit formula.

### 2.4 Operational treatment

The system must preserve the internal transfer value for:

- control
- comparison with Excel history
- traceability of transfer into structure
- management reporting if needed

It must be explicitly labeled:

- `control_only = true`
- `not_in_liquidation_basis = true`

### 2.5 Settlement effect

In v1, the `+500` does not create an automatic payable, fee, or distribution item.

## 3. Tax Treatment Boundary

### 3.1 Principle

The liquidation engine is an economic engine, not a fiscal engine.

### 3.2 Economic layer

Recommended v1 fields:

- `tax_regime: REBU, IVA, UNKNOWN`
- `amounts_recorded_as: gross, net, mixed, unknown`

### 3.3 Fiscal layer

The fiscal layer is outside v1 and may later calculate:

- VAT payable
- REBU margin treatment
- withholding or tax adjustments
- accounting entries

### 3.4 v1 practical rule

The engine works with the exact economic amounts entered by the operator.

Tax regime is stored as metadata and warning context.

No automatic IVA/REBU transformation is done by the engine in v1.

### 3.5 v1 control

If a car operation is marked `IVA` or `REBU`, the system should require the operator to confirm whether entered purchase and sale amounts are:

- gross amounts
- net amounts

## 4. Investor Percentage Snapshot Rule

### 4.1 Recommended rule for v1

Use the liquidation date snapshot.

`ownership_snapshot_used = percentages effective on liquidation_confirmation_date`

### 4.2 Justification

- liquidation is the moment economic result becomes distributable
- expenses and sale may occur over different periods
- ownership can change between purchase and sale
- using liquidation date aligns with when payout is actually determined

### 4.3 Governance

Each liquidation must store:

- snapshot date used
- investor percentages applied
- whether automatic or manual override

### 4.4 Manual override

Allowed only with explicit reason:

- legacy Excel reconciliation
- legal agreement exception
- correction of missing ownership history

## 5. Negative Result / Loss Handling

### 5.1 Recommended v1 rule

If `net_result <= 0`:

- `structure_share = 0`
- `andres_share = 0`
- the full negative result is allocated to the investor side

If `net_result < 0`:

- `investor_share = net_result`
- `investor_allocation_i = investor_share * investor_pct_i`

These allocations are negative.

## 6. Post-Liquidation Adjustments

### 6.1 Late expenses

A late expense is any approved cost linked to a car after liquidation confirmation.

### 6.2 v1 rule

Late expenses do not silently modify a closed liquidation.

They create an adjustment workflow.

### 6.3 Recommended handling

If a late expense appears after closure:

1. create the expense
2. mark it as `post_liquidation = true`
3. reopen or adjust liquidation
4. generate a liquidation adjustment entry
5. generate delta allocations only

### 6.4 Corrections

Corrections after closure must create:

- revised liquidation version
- prior version preserved
- delta per investor
- payout adjustment status

### 6.5 Reopened liquidation

A reopened liquidation must:

- keep original version immutable
- create version 2, 3, etc.
- calculate difference vs previous confirmed version

### 6.6 Adjusted payouts

Payout status must distinguish:

- calculated
- approved
- paid
- partially adjusted
- clawback due
- supplemental payment due

### 6.7 v1 recommendation

Allow both methods, with owner policy selection:

- direct settlement now
- carry-forward offset against future distributions

## 7. HVNH / External Returns

### 7.1 Nature

HVNH is a separate return engine from the car business.

### 7.2 Monthly allocation rule

Use the ownership snapshot effective on the last calendar day of the month of the return period.

`hvnh_allocation_i(month) = monthly_hvnh_amount * investor_pct_i(month_end_snapshot)`

### 7.3 Same or independent snapshot rule

Use the same ownership framework as car liquidations, but a different timing trigger:

- car liquidation: snapshot on liquidation confirmation date
- HVNH: snapshot on period-end date

### 7.4 Manual override

Allowed only for:

- legacy reconciliation
- contractual exception
- corrected investor register

## 8. Required Data Fields

### 8.1 Investor

- investor_id
- investor_name
- status
- tax_identifier if available
- start_date
- end_date if inactive

### 8.2 Ownership snapshot

- snapshot_id
- effective_from
- effective_to
- investor_id
- ownership_percentage
- source: automatic, imported, manual
- reason if manual

### 8.3 Car operation

- car_operation_id
- vehicle_reference
- plate if available
- VIN if available
- make/model text
- operation_status
- sourced_by_andres
- included_in_shared_structure
- operation_open_date
- notes

### 8.4 Acquisition

- acquisition_id
- car_operation_id
- acquisition_date
- real_acquisition_cost
- currency
- amount_basis: gross/net
- tax_regime: REBU/IVA/UNKNOWN
- supplier/source
- supporting_reference

### 8.5 Internal transfer

- car_operation_id
- transfer_date
- markup_amount
- internal_transfer_value
- control_only flag

### 8.6 Expense

- expense_id
- car_operation_id
- expense_date
- category
- description
- amount
- currency
- amount_basis: gross/net/unknown
- supplier
- document_reference
- approved flag
- post_liquidation flag

### 8.7 Sale

- sale_id
- car_operation_id
- sale_date
- sale_price
- currency
- amount_basis: gross/net
- tax_regime: REBU/IVA/UNKNOWN
- customer/reference
- collection_status
- amount_collected
- collection_date if fully collected

### 8.8 Liquidation

- liquidation_id
- car_operation_id
- liquidation_version
- liquidation_status
- liquidation_confirmation_date
- ownership_snapshot_date_used
- real_acquisition_cost_used
- total_expenses_used
- sale_price_used
- gross_result
- net_result
- structure_share
- andres_share
- investor_share
- rule_version
- notes
- manual_override flag

### 8.9 Investor allocation

- allocation_id
- liquidation_id
- investor_id
- ownership_percentage_used
- allocated_amount
- payout_status
- payout_date if paid
- adjustment_balance

### 8.10 External return period

- external_return_period_id
- source_name
- period_start
- period_end
- period_label
- gross_amount
- status
- snapshot_date_used

### 8.11 External return allocation

- external_return_allocation_id
- external_return_period_id
- investor_id
- ownership_percentage_used
- allocated_amount
- payout_status

## 9. Edge Cases

The system must support:

- missing expenses
- car not yet sold
- sold but not fully collected
- negative result
- inconsistent Excel source data
- fiscal regime ambiguity
- ownership percentages not totaling 100%
- late ownership change
- duplicate expenses
- manual legacy overrides

## 10. Decisions the owner must confirm before implementation

1. Loss-sharing policy
2. Collection gate for payouts
3. Tax amount entry basis
4. Ownership snapshot date for car liquidations
5. Ownership snapshot date for HVNH
6. Treatment of the `+500`
7. Adjustment settlement policy
8. Can manual overrides create final allocations
9. Definition of approved expense

