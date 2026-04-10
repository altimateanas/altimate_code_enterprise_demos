-- =============================================================================
-- readmission_analysis.sql
-- Readmission analysis with correlated subquery instead of window function
--
-- Anti-patterns included:
--   - select_star
--   - unnecessary_subqueries
--   - missing_partition_filter
--   - correlated_subquery
-- =============================================================================

-- ANTI-PATTERN: SELECT * — retrieves all columns including unnecessary data
-- This prevents pushdown optimization and makes queries fragile to schema changes.
SELECT *
FROM patients
LIMIT 1000

