BEGIN;

INSERT INTO external_return_sources (
    code,
    name,
    source_type,
    status
) VALUES (
    'HVNH',
    'HVNH',
    'loan',
    'active'
)
ON CONFLICT (code) DO NOTHING;

COMMIT;

-- Note:
-- Seeds the minimum external return source required by v1: HVNH.
