BEGIN;

CREATE TABLE acquisitions (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_operation_id bigint NOT NULL,
    acquisition_date date NOT NULL,
    real_acquisition_cost numeric(14,2) NOT NULL,
    currency_code char(3) NOT NULL DEFAULT 'EUR',
    amount_basis text NOT NULL DEFAULT 'unknown',
    tax_regime text NOT NULL DEFAULT 'UNKNOWN',
    source_name text,
    document_ref text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_acquisitions_car_operation_id
        FOREIGN KEY (car_operation_id) REFERENCES car_operations (id),
    CONSTRAINT uq_acquisitions_car_operation_id UNIQUE (car_operation_id),
    CONSTRAINT chk_acquisitions_cost
        CHECK (real_acquisition_cost >= 0),
    CONSTRAINT chk_acquisitions_amount_basis
        CHECK (amount_basis IN ('gross', 'net', 'unknown', 'mixed')),
    CONSTRAINT chk_acquisitions_tax_regime
        CHECK (tax_regime IN ('IVA', 'REBU', 'UNKNOWN'))
);

CREATE INDEX ix_acquisitions_acquisition_date
    ON acquisitions (acquisition_date);

CREATE TABLE internal_transfers (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_operation_id bigint NOT NULL,
    transfer_date date NOT NULL,
    markup_amount numeric(14,2) NOT NULL DEFAULT 500.00,
    internal_transfer_value numeric(14,2) NOT NULL,
    control_only boolean NOT NULL DEFAULT true,
    excluded_from_profit boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_internal_transfers_car_operation_id
        FOREIGN KEY (car_operation_id) REFERENCES car_operations (id),
    CONSTRAINT uq_internal_transfers_car_operation_id UNIQUE (car_operation_id),
    CONSTRAINT chk_internal_transfers_markup
        CHECK (markup_amount >= 0),
    CONSTRAINT chk_internal_transfers_control_only
        CHECK (control_only = true),
    CONSTRAINT chk_internal_transfers_excluded_from_profit
        CHECK (excluded_from_profit = true)
);

CREATE INDEX ix_internal_transfers_transfer_date
    ON internal_transfers (transfer_date);

CREATE TABLE expenses (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_operation_id bigint NOT NULL,
    expense_date date NOT NULL,
    category text NOT NULL,
    description text,
    amount numeric(14,2) NOT NULL,
    currency_code char(3) NOT NULL DEFAULT 'EUR',
    amount_basis text NOT NULL DEFAULT 'unknown',
    supplier_name text,
    document_ref text,
    approved boolean NOT NULL DEFAULT false,
    post_liquidation boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_expenses_car_operation_id
        FOREIGN KEY (car_operation_id) REFERENCES car_operations (id),
    CONSTRAINT chk_expenses_amount
        CHECK (amount >= 0),
    CONSTRAINT chk_expenses_category
        CHECK (
            category IN (
                'registration',
                'itv',
                'plates',
                'workshop',
                'transport',
                'fuel',
                'gestoria',
                'cleaning',
                'accessories',
                'other'
            )
        ),
    CONSTRAINT chk_expenses_amount_basis
        CHECK (amount_basis IN ('gross', 'net', 'unknown', 'mixed')),
    CONSTRAINT chk_expenses_other_description
        CHECK (category <> 'other' OR description IS NOT NULL)
);

CREATE INDEX ix_expenses_car_operation_id
    ON expenses (car_operation_id);
CREATE INDEX ix_expenses_expense_date
    ON expenses (expense_date);
CREATE INDEX ix_expenses_approved
    ON expenses (approved);
CREATE INDEX ix_expenses_post_liquidation
    ON expenses (post_liquidation);
CREATE INDEX ix_expenses_duplicate_detection
    ON expenses (car_operation_id, expense_date, amount, supplier_name, document_ref);

CREATE TABLE sales (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_operation_id bigint NOT NULL,
    sale_date date NOT NULL,
    sale_price numeric(14,2) NOT NULL,
    currency_code char(3) NOT NULL DEFAULT 'EUR',
    amount_basis text NOT NULL DEFAULT 'unknown',
    tax_regime text NOT NULL DEFAULT 'UNKNOWN',
    customer_name text,
    collection_status text NOT NULL DEFAULT 'pending',
    amount_collected numeric(14,2) NOT NULL DEFAULT 0.00,
    fully_collected_at date,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_sales_car_operation_id
        FOREIGN KEY (car_operation_id) REFERENCES car_operations (id),
    CONSTRAINT uq_sales_car_operation_id UNIQUE (car_operation_id),
    CONSTRAINT chk_sales_price
        CHECK (sale_price >= 0),
    CONSTRAINT chk_sales_amount_collected
        CHECK (amount_collected >= 0),
    CONSTRAINT chk_sales_amount_basis
        CHECK (amount_basis IN ('gross', 'net', 'unknown', 'mixed')),
    CONSTRAINT chk_sales_tax_regime
        CHECK (tax_regime IN ('IVA', 'REBU', 'UNKNOWN')),
    CONSTRAINT chk_sales_collection_status
        CHECK (collection_status IN ('pending', 'partial', 'fully_collected')),
    CONSTRAINT chk_sales_fully_collected_at
        CHECK (
            collection_status <> 'fully_collected'
            OR fully_collected_at IS NOT NULL
        )
);

CREATE INDEX ix_sales_sale_date
    ON sales (sale_date);
CREATE INDEX ix_sales_collection_status
    ON sales (collection_status);

COMMIT;

-- Note:
-- Creates the economic input tables for car operations:
-- acquisitions, internal_transfers, expenses, and sales.
