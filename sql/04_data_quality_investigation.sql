/*
=========================================================

PURPOSE:
This script contains targeted SQL investigations performed
after the initial data profiling stage.

The queries help examine specific data quality issues,
understand their causes, and establish appropriate handling
rules for the automated ETL procedures.

IMPORTANT:
Data cleaning and transformation are implemented inside
the stored procedures documented in:

06_etl_stored_procedures.sql

This file focuses on investigation rather than duplicating
the cleaning logic.

=========================================================
*/

-- ======================================================
-- 1. INVESTIGATE POTENTIAL DUPLICATE DEPARTMENT
-- ======================================================

SELECT *
FROM department
WHERE LOWER(TRIM(department_name)) = 'human resource'
  AND LOWER(TRIM(location)) = 'berlin'
  AND TRIM(budget) = '1400000'
  AND LOWER(TRIM(manager_name)) = 'cristian santos'
  AND UPPER(TRIM(cost_center)) = 'CC-104';


-- ====================================================================
-- 2. INVESTIGATE date_of_birth FOR POTENTIAL  UNSUAL DATE OF BIRTH
-- ===================================================================

SELECT SUBSTRING(date_of_birth FROM '(?:19|20)\d{2}[-/.]\d{2}') AS year_month,
    COUNT(*) AS row_count
FROM staging_table
GROUP BY 1
ORDER BY 1;



-- =======================================================
-- 3. INVESTIGATE hire_date FOR POTENTIAL UNSUAL HIRE DATE
-- ========================================================

SELECT *
FROM employee
WHERE SUBSTRING(hire_date FROM '(?:19|20)\d{2}')::INT > 2025;


-- =============================================================
-- 4. INVESTIGATE termination_date FOR POTENTIAL UNSUAL TERMINATION DATE
-- ======================================================================
SELECT SUBSTRING(termination_date FROM '(?:19|20)\d{2}[-/.]\d{2}') AS year_month,
    COUNT(*) AS row_count
FROM employee
GROUP BY 1
ORDER BY 1;

-- ======================================================
-- 5. INVESTIGATE HR FACT RECORDS WITH NO EMPLOYEE MATCH
-- ======================================================

SELECT f.*
FROM fact_hr_records f
LEFT JOIN employee e
    ON TRIM(f.employee_id)::INT = e.employee_id
WHERE e.employee_id IS NULL;


-- =====================================================
-- 6. INVESTIGATE LATEST attrition_flag WITH employement_status
-- =============================================================







