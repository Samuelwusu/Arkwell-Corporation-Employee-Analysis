/*
=========================================================
FILE: 03_data_profiling.sql

PURPOSE:
This script contains SQL queries used to examine the raw HR
datasets before implementing the automated ETL process.

The profiling process helps identify missing values,
duplicate records, inconsistent values, and other potential
data quality issues.

=========================================================
*/


-- ======================================================
-- 1. EMPLOYEE DATA PROFILING
-- ======================================================

-- 1.1 Total number of employee records

SELECT COUNT(*) AS total_employee_records
FROM employee;


-- 1.2 Number of unique employee IDs

SELECT COUNT(DISTINCT employee_id) AS unique_employee_ids
FROM employee;


-- 1.3 Investigate duplicate employee IDs

SELECT
    employee_id,
    COUNT(*) AS record_count
FROM employee
GROUP BY employee_id
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


-- 1.4 Identify missing employee IDs

SELECT *
FROM employee
WHERE employee_id IS NULL;

--1.5 Investigate different kind cleaning needed for each column and standardization
SELECT *
FROM employee
LIMIT 20;


-- ======================================================
-- 2. DEPARTMENT DATA PROFILING
-- ======================================================
--2.1 Investigate department for quality issue and standardization
SELECT *
FROM department;
-- 2.2 Total number of department records

SELECT COUNT(*) AS total_department_records
FROM department;


-- 2.3 Identify repeated department IDs

SELECT
    department_id,
    COUNT(*) AS record_count
FROM department
GROUP BY department_id
HAVING COUNT(*) > 1;





-- ======================================================
-- 3. HR FACT DATA PROFILING
-- ======================================================

-- 3.1 Total number of HR fact records

SELECT COUNT(*) AS total_fact_records
FROM fact_hr_records;

--3.2 Investigate each column for data quality issue and standardization
 SELECT *
FROM fact_hr_records;


-- 3.3 Identify duplicate employee-year combinations

SELECT
    employee_id,
    year,
    COUNT(*) AS record_count
FROM fact_hr_records
GROUP BY employee_id, year
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


