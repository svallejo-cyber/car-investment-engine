BEGIN;

ALTER TABLE ownership_snapshots
    ADD CONSTRAINT ex_ownership_snapshots_no_overlap
    EXCLUDE USING gist (
        investor_id WITH =,
        daterange(
            effective_from,
            COALESCE(effective_to + 1, 'infinity'::date),
            '[)'
        ) WITH &&
    );

CREATE UNIQUE INDEX ux_liquidations_one_confirmed_current_per_operation
    ON liquidations (car_operation_id)
    WHERE status = 'confirmed';

CREATE UNIQUE INDEX ux_liquidations_one_draft_per_operation
    ON liquidations (car_operation_id)
    WHERE status = 'draft';

CREATE UNIQUE INDEX ux_external_return_periods_one_confirmed_current
    ON external_return_periods (source_id, period_start, period_end)
    WHERE status = 'confirmed';

CREATE UNIQUE INDEX ux_external_return_periods_one_draft_current
    ON external_return_periods (source_id, period_start, period_end)
    WHERE status = 'draft';

COMMIT;

-- Note:
-- Adds advanced integrity protections:
-- no overlapping ownership snapshots and only one current draft/confirmed version.
