BEGIN;

CREATE TABLE liquidations (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_operation_id bigint NOT NULL,
    version_no integer NOT NULL,
    status text NOT NULL DEFAULT 'draft',
    rule_version text NOT NULL DEFAULT 'v1',
    liquidation_confirmation_date date,
    snapshot_date_used date,
    snapshot_mode text NOT NULL DEFAULT 'automatic',
    manual_override boolean NOT NULL DEFAULT false,
    override_reason text,
    real_acquisition_cost_used numeric(14,2),
    sale_price_used numeric(14,2),
    total_expenses_used numeric(14,2),
    gross_result numeric(14,2),
    net_result numeric(14,2),
    structure_share numeric(14,2),
    andres_share numeric(14,2),
    investor_share numeric(14,2),
    supersedes_liquidation_id bigint,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_liquidations_car_operation_id
        FOREIGN KEY (car_operation_id) REFERENCES car_operations (id),
    CONSTRAINT fk_liquidations_supersedes_liquidation_id
        FOREIGN KEY (supersedes_liquidation_id) REFERENCES liquidations (id),
    CONSTRAINT uq_liquidations_operation_version
        UNIQUE (car_operation_id, version_no),
    CONSTRAINT chk_liquidations_version_no
        CHECK (version_no >= 1),
    CONSTRAINT chk_liquidations_status
        CHECK (status IN ('draft', 'confirmed', 'superseded')),
    CONSTRAINT chk_liquidations_snapshot_mode
        CHECK (snapshot_mode IN ('automatic', 'manual')),
    CONSTRAINT chk_liquidations_manual_reason
        CHECK (manual_override = false OR override_reason IS NOT NULL),
    CONSTRAINT chk_liquidations_supersede_self
        CHECK (supersedes_liquidation_id IS NULL OR supersedes_liquidation_id <> id),
    CONSTRAINT chk_liquidations_confirmed_fields
        CHECK (
            status = 'draft'
            OR (
                liquidation_confirmation_date IS NOT NULL
                AND snapshot_date_used IS NOT NULL
                AND real_acquisition_cost_used IS NOT NULL
                AND sale_price_used IS NOT NULL
                AND total_expenses_used IS NOT NULL
                AND gross_result IS NOT NULL
                AND net_result IS NOT NULL
                AND structure_share IS NOT NULL
                AND andres_share IS NOT NULL
                AND investor_share IS NOT NULL
            )
        )
);

CREATE INDEX ix_liquidations_car_operation_id
    ON liquidations (car_operation_id);
CREATE INDEX ix_liquidations_status
    ON liquidations (status);
CREATE INDEX ix_liquidations_confirmation_date
    ON liquidations (liquidation_confirmation_date);

CREATE TABLE external_return_periods (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_id bigint NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    period_label text NOT NULL,
    version_no integer NOT NULL,
    status text NOT NULL DEFAULT 'draft',
    gross_amount numeric(14,2) NOT NULL,
    snapshot_date_used date,
    snapshot_mode text NOT NULL DEFAULT 'automatic',
    manual_override boolean NOT NULL DEFAULT false,
    override_reason text,
    confirmed_at timestamptz,
    supersedes_period_id bigint,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_external_return_periods_source_id
        FOREIGN KEY (source_id) REFERENCES external_return_sources (id),
    CONSTRAINT fk_external_return_periods_supersedes_period_id
        FOREIGN KEY (supersedes_period_id) REFERENCES external_return_periods (id),
    CONSTRAINT uq_external_return_periods_version
        UNIQUE (source_id, period_start, period_end, version_no),
    CONSTRAINT chk_external_return_periods_dates
        CHECK (period_end >= period_start),
    CONSTRAINT chk_external_return_periods_version_no
        CHECK (version_no >= 1),
    CONSTRAINT chk_external_return_periods_status
        CHECK (status IN ('draft', 'confirmed', 'superseded')),
    CONSTRAINT chk_external_return_periods_amount
        CHECK (gross_amount >= 0),
    CONSTRAINT chk_external_return_periods_snapshot_mode
        CHECK (snapshot_mode IN ('automatic', 'manual')),
    CONSTRAINT chk_external_return_periods_manual_reason
        CHECK (manual_override = false OR override_reason IS NOT NULL),
    CONSTRAINT chk_external_return_periods_supersede_self
        CHECK (supersedes_period_id IS NULL OR supersedes_period_id <> id),
    CONSTRAINT chk_external_return_periods_confirmed_fields
        CHECK (
            status = 'draft'
            OR (
                confirmed_at IS NOT NULL
                AND snapshot_date_used IS NOT NULL
            )
        )
);

CREATE INDEX ix_external_return_periods_source_period
    ON external_return_periods (source_id, period_start, period_end);
CREATE INDEX ix_external_return_periods_status
    ON external_return_periods (status);

COMMIT;

-- Note:
-- Creates the two versioned result tables:
-- liquidations and external_return_periods.
