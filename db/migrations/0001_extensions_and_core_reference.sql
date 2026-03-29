BEGIN;

-- Required PostgreSQL extension for later exclusion constraints on ownership snapshots.
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE investors (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL,
    name text NOT NULL,
    tax_id text,
    status text NOT NULL DEFAULT 'active',
    start_date date NOT NULL,
    end_date date,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_investors_code UNIQUE (code),
    CONSTRAINT chk_investors_status
        CHECK (status IN ('active', 'inactive')),
    CONSTRAINT chk_investors_dates
        CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE INDEX ix_investors_status ON investors (status);
CREATE INDEX ix_investors_name ON investors (name);

CREATE TABLE external_return_sources (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL,
    name text NOT NULL,
    source_type text NOT NULL,
    status text NOT NULL DEFAULT 'active',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_external_return_sources_code UNIQUE (code),
    CONSTRAINT chk_external_return_sources_source_type
        CHECK (source_type IN ('loan', 'investment')),
    CONSTRAINT chk_external_return_sources_status
        CHECK (status IN ('active', 'inactive'))
);

CREATE INDEX ix_external_return_sources_status
    ON external_return_sources (status);

COMMIT;

-- Note:
-- Creates the required PostgreSQL extension plus the two root reference tables:
-- investors and external_return_sources.
