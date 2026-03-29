BEGIN;

CREATE TABLE audit_events (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entity_type text NOT NULL,
    entity_id bigint NOT NULL,
    action_type text NOT NULL,
    actor_identifier text,
    action_reason text,
    before_payload jsonb,
    after_payload jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_audit_events_entity_type
        CHECK (
            entity_type IN (
                'investor',
                'ownership_snapshot',
                'car_operation',
                'acquisition',
                'internal_transfer',
                'expense',
                'sale',
                'liquidation',
                'liquidation_allocation',
                'external_return_source',
                'external_return_period',
                'external_return_allocation'
            )
        ),
    CONSTRAINT chk_audit_events_action_type
        CHECK (
            action_type IN (
                'create',
                'update',
                'delete',
                'approve',
                'confirm',
                'supersede',
                'pay',
                'override',
                'adjust'
            )
        )
);

CREATE INDEX ix_audit_events_entity
    ON audit_events (entity_type, entity_id, created_at DESC);
CREATE INDEX ix_audit_events_created_at
    ON audit_events (created_at DESC);
CREATE INDEX ix_audit_events_actor_identifier
    ON audit_events (actor_identifier);

COMMIT;

-- Note:
-- Creates the minimum audit_events table with flexible JSON payload support.
