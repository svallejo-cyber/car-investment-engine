BEGIN;

CREATE TABLE liquidation_allocations (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    liquidation_id bigint NOT NULL,
    investor_id bigint NOT NULL,
    ownership_pct_used numeric(9,8) NOT NULL,
    allocated_amount numeric(14,2) NOT NULL,
    payout_status text NOT NULL DEFAULT 'calculated',
    approved_at timestamptz,
    paid_at timestamptz,
    adjustment_balance numeric(14,2) NOT NULL DEFAULT 0.00,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_liquidation_allocations_liquidation_id
        FOREIGN KEY (liquidation_id) REFERENCES liquidations (id),
    CONSTRAINT fk_liquidation_allocations_investor_id
        FOREIGN KEY (investor_id) REFERENCES investors (id),
    CONSTRAINT uq_liquidation_allocations_liquidation_investor
        UNIQUE (liquidation_id, investor_id),
    CONSTRAINT chk_liquidation_allocations_pct
        CHECK (ownership_pct_used >= 0 AND ownership_pct_used <= 1),
    CONSTRAINT chk_liquidation_allocations_payout_status
        CHECK (payout_status IN ('calculated', 'approved', 'paid', 'adjusted')),
    CONSTRAINT chk_liquidation_allocations_approved_at
        CHECK (
            payout_status <> 'approved'
            OR approved_at IS NOT NULL
            OR paid_at IS NOT NULL
        ),
    CONSTRAINT chk_liquidation_allocations_paid_at
        CHECK (
            payout_status <> 'paid'
            OR paid_at IS NOT NULL
        )
);

CREATE INDEX ix_liquidation_allocations_liquidation_id
    ON liquidation_allocations (liquidation_id);
CREATE INDEX ix_liquidation_allocations_investor_id
    ON liquidation_allocations (investor_id);
CREATE INDEX ix_liquidation_allocations_payout_status
    ON liquidation_allocations (payout_status);

CREATE TABLE external_return_allocations (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    external_return_period_id bigint NOT NULL,
    investor_id bigint NOT NULL,
    ownership_pct_used numeric(9,8) NOT NULL,
    allocated_amount numeric(14,2) NOT NULL,
    payout_status text NOT NULL DEFAULT 'calculated',
    approved_at timestamptz,
    paid_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_external_return_allocations_period_id
        FOREIGN KEY (external_return_period_id) REFERENCES external_return_periods (id),
    CONSTRAINT fk_external_return_allocations_investor_id
        FOREIGN KEY (investor_id) REFERENCES investors (id),
    CONSTRAINT uq_external_return_allocations_period_investor
        UNIQUE (external_return_period_id, investor_id),
    CONSTRAINT chk_external_return_allocations_pct
        CHECK (ownership_pct_used >= 0 AND ownership_pct_used <= 1),
    CONSTRAINT chk_external_return_allocations_payout_status
        CHECK (payout_status IN ('calculated', 'approved', 'paid', 'adjusted'))
);

CREATE INDEX ix_external_return_allocations_period_id
    ON external_return_allocations (external_return_period_id);
CREATE INDEX ix_external_return_allocations_investor_id
    ON external_return_allocations (investor_id);
CREATE INDEX ix_external_return_allocations_payout_status
    ON external_return_allocations (payout_status);

COMMIT;

-- Note:
-- Creates investor allocation tables for both liquidations and external returns.
