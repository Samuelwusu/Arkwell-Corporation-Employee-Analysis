/*
=========================================================
PURPOSE:
This script executes the complete HR ETL pipeline.

The integrated pipeline coordinates the execution of the
department, employee, and HR fact stored procedures.

EXECUTION ORDER:

1. Department ETL
2. Employee ETL
3. HR Fact ETL

=========================================================
*/


CREATE OR REPLACE PROCEDURE run_entire_star_schema_pipeline()
LANGUAGE plpgsql
AS $$
BEGIN

CALL automate_department_pipeline();

CALL automate_employee_pipeline();

CALL automate_hr_fact_records();

END;
$$;

CALL run_entire_star_schema_pipeline();



