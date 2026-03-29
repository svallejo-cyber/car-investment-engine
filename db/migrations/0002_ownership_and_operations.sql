BEGIN;

CREATE TABLE ownership_snapshots (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    investor_id bigint NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    ownership_pct numeric(9,8) NOT NULL,
    source_type text NOT NULL DEFAULT 'automatic',
    override_reason text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_ownership_snapshots_investor_id
        FOREIGN KEY (investor_id) REFERENCES investors (id),
    CONSTRAINT chk_ownership_snapshots_pct
        CHECK (ownership_pct >= 0 AND ownership_pct <= 1),
    CONSTRAINT chk_ownership_snapshots_dates
        CHECK (effective_to IS NULL OR effective_to >= effective_from),
    CONSTRAINT chk_ownership_snapshots_source_type
        CHECK (source_type IN ('automatic', 'imported', 'manual')),
    CONSTRAINT chk_ownership_snapshots_manual_reason
        CHECK (source_type <> 'manual' OR override_reason IS NOT NULL)
);

CREATE INDEX ix_ownership_snapshots_investor_id
    ON ownership_snapshots (investor_id);
CREATE INDEX ix_ownership_snapshots_effective_from
    ON ownership_snapshots (effective_from);
CREATE INDEX ix_ownership_snapshots_effective_range
    ON ownership_snapshots (investor_id, effective_from, effective_to);

CREATE TABLE car_operations (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operation_code text NOT NULL,
    vehicle_label text NOT NULL,
    plate text,
    vin text,
    make text,
    model text,
    version_text text,
    included_in_structure boolean NOT NULL DEFAULT false,
    sourced_by_andres boolean NOT NULL DEFAULT true,
    operation_status text NOT NULL DEFAULT 'open',
    opened_at date NOT NULL,
    notes text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_car_operations_operation_code UNIQUE (operation_code),
    CONSTRAINT chk_car_operations_status
        CHECK (operation_status IN ('open', 'sold', 'liquidated', 'closed'))
);

CREATE INDEX ix_car_operations_status
    ON car_operations (operation_status);
CREATE INDEX ix_car_operations_plate
    ON car_operations (plate);
CREATE INDEX ix_car_operations_vin
    ON car_operations (vin);
CREATE INDEX ix_car_operations_included_in_structure
    ON car_operations (included_in_structure);

COMMIT;

-- Note:
-- Creates ownership_snapshots and car_operations with their core checks
-- and lookup indexes. The no-overlap exclusion constraint is added later.
