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


WITH latest_fact_records AS (
    SELECT DISTINCT ON (employee_id) 
        employee_id,
        year AS latest_fact_year,
        attrition_flag AS latest_attrition_flag
    FROM prod_hr_fact
    ORDER BY employee_id, year DESC 
)
SELECT 
    e.employee_id,
    e.employee_status,
    e.termination_date,
    EXTRACT(YEAR FROM e.termination_date) AS termination_year,
    lf.latest_fact_year,
    lf.latest_attrition_flag
FROM prod_hr_employee e
JOIN latest_fact_records lf ON e.employee_id = lf.employee_id
WHERE 
    (e.employee_status = 'Active' AND lf.latest_attrition_flag = 'Yes')
    OR
    (e.employee_status = 'Terminated' AND lf.latest_attrition_flag = 'No')
ORDER BY e.employee_id;
/*
==================================================================================================
NOTE: This was investigated after the ETL pipeline and was corrected in entered into the pipeline,
        that is why investigation was done in the production table.
================================================================================================
*/





