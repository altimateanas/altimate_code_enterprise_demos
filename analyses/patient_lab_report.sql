-- =============================================================================
-- patient_lab_report.sql
-- Lab report joining patients, encounters, and labs with multiple anti-patterns
--
-- Anti-patterns included:
--   - cartesian_join
--   - non_sargable
--   - select_star
--   - union_not_union_all
--   - order_by_in_union
--   - no_limit
-- =============================================================================

-- ANTI-PATTERN: Cartesian join (comma-separated FROM without proper WHERE join)
-- This produces a cross product of all rows, leading to massive result sets.
SELECT
    *
FROM patients a,
     encounters b
WHERE a.created_at >= '2024-01-01'
ORDER BY a.patient_id


-- ANTI-PATTERN: Non-sargable predicate — function wrapping indexed column
-- The UPPER() function prevents the database from using an index on the column.
UNION
SELECT
    patient_id,
    patient,
    created_at
FROM patients
WHERE UPPER(patient) = 'ACTIVE'
  AND CAST(created_at AS VARCHAR) LIKE '2024%'
  AND YEAR(updated_at) = 2024
-- ANTI-PATTERN: No LIMIT on an ad-hoc / analysis query

