/*
PURPOSE:
This script contains the PostgreSQL stored procedures
developed to automate the HR data preparation and loading
process.

The procedures perform data cleaning, standardisation,
data type transformation, validation, and loading into
the production tables.

PROCEDURES:

automate_department_pipeline()

automate_employee_pipeline()

automate_hr_fact_records()

run_entire_star_schema_pipeline()

The individual procedures process their respective staging
tables and load the transformed records into the corresponding
production tables.

=========================================================
*/

-- ======================================================
-- 1. DEPARTMENT ETL PROCEDURE
-- ======================================================

CREATE OR REPLACE PROCEDURE automate_department_pipeline()
LANGUAGE plpgsql
AS $$
BEGIN

INSERT INTO prod_hr_department (department_id, department_name, division, location, budget, manager_name, cost_center)

WITH department_clean AS (

SELECT TRIM(department_id)::INT                                                       AS department_id,

INITCAP(TRIM(department_name))                                                        AS department_name,

INITCAP(TRIM(division))                                                               AS division,

INITCAP(TRIM(location))                                                               AS location,

REPLACE(REPLACE(TRIM(budget),'€',''),',','')::NUMERIC                                 AS budget,

INITCAP(TRIM(manager_name))                                                           AS manager_name,

UPPER(TRIM(cost_center))                                                              AS cost_center

FROM department

WHERE NOT (department_id = '11'
        AND LOWER(TRIM(department_name)) = 'human resource'
        AND LOWER(TRIM(location)) = 'berlin'
        AND TRIM(budget) = '1400000'
        AND LOWER(TRIM(manager_name)) = 'cristian santos'
        AND UPPER(TRIM(cost_center)) = 'CC-104'
    ))

SELECT department_id,
       department_name,
	   division,
	   location,
	   budget,
	   manager_name,
	   cost_center
FROM department_clean
 
ON CONFLICT (department_id)
DO UPDATE SET
department_name = EXCLUDED.department_name,
division = EXCLUDED.division,
location = EXCLUDED.location,
budget = EXCLUDED.budget,
manager_name = EXCLUDED.manager_name,
cost_center = EXCLUDED.cost_center;

TRUNCATE TABLE department;
END;
$$;


-- ======================================================
-- 2. EMPLOYEE ETL PROCEDURE
-- ======================================================

CREATE OR REPLACE PROCEDURE automate_employee_pipeline()
LANGUAGE plpgsql
AS $$
BEGIN

INSERT INTO prod_hr_employee(employee_id, first_name, last_name, gender, date_of_birth, 
        hire_date, termination_date, marital_status, education_level, 
        job_level, job_title, department_id, employee_status, employee_email,
		employment_status_quality,age_quality_flag,hire_date_quality_flag)


WITH duplicate_cte1 AS (

SELECT *,
ROW_NUMBER()OVER(PARTITION BY employee_id)                                                              AS row_num
FROM employee),


employee_clean AS(

SELECT TRIM(employee_id)::INT                                                                           AS employee_id,
       INITCAP(TRIM(first_name))                                                                        AS first_name,
	   INITCAP(TRIM(last_name))                                                                         AS last_name,
CASE
       WHEN LOWER(TRIM(gender)) IN ('female','f') THEN 'Female'
	   WHEN LOWER(TRIM(gender)) IN ('male', 'm')  THEN 'Male'
	   ELSE 'Unknown' END                                                                               AS gender,
CASE
       --1. YYYY-MM-DD or YYYY/MM/DD (e.g, 2004-07-27, 2004/07/27)
	   WHEN date_of_birth ~ '^\d{4}[-/]\d{2}[-/]\d{2}$'
	   THEN TO_DATE(REPLACE(date_of_birth,'/','-'),'YYYY-MM-DD')
	   
       -- 2. Explicitly catch DD-MM-YYYY when Day > 12 (e.g., 27-07-2004)
        WHEN date_of_birth ~ '^(1[3-9]|[23]\d)[-/]\d{2}[-/]\d{4}$' 
        THEN TO_DATE(REPLACE(date_of_birth, '/', '-'), 'DD-MM-YYYY')

        -- 3. Standard MM-DD-YYYY or MM/DD/YYYY (e.g., 07-27-2004)
        WHEN date_of_birth ~ '^\d{2}[-/]\d{2}[-/]\d{4}$' 
        THEN TO_DATE(REPLACE(date_of_birth, '/', '-'), 'MM-DD-YYYY')

        -- 4. Missing leading zeros (e.g., 7/27/2004 or 27/7/2004)
        WHEN date_of_birth ~ '^\d{1,2}[-/]\d{1,2}[-/]\d{4}$' 
        THEN TO_DATE(REPLACE(date_of_birth, '/', '-'), 'MM-DD-YYYY')

	     --5.DD.MM.YYYY (e.g., 09.08.2022)
        WHEN date_of_birth ~ '^\d{2}\.\d{2}\.\d{4}$'
        THEN TO_DATE(date_of_birth, 'DD.MM.YYYY')

        -- 6. Text Format (e.g., "July 27, 2004")
        WHEN date_of_birth ~ '^[A-Za-z]+ \d{1,2},? \d{4}$' 
        THEN TO_DATE(REPLACE(date_of_birth, ',', ''), 'Month DD YYYY')

        -- 7. Pure Numbers (e.g., 20040727)
        WHEN date_of_birth ~ '^\d{8}$' 
        THEN TO_DATE(date_of_birth, 'YYYYMMDD')
		ELSE NULL END                                                               AS date_of_birth,

CASE
        WHEN hire_date ~ '^\d{4}-\d{2}-\d{2}$'
            THEN hire_date::DATE

        WHEN hire_date ~ '^\d{2}\.\d{2}\.\d{4}$'
            THEN TO_DATE(hire_date, 'DD.MM.YYYY')

        WHEN hire_date ~ '^\d{2}/\d{2}/\d{4}$'
             AND SPLIT_PART(hire_date, '/', 2)::INT > 12
            THEN TO_DATE(hire_date, 'MM/DD/YYYY')

        WHEN hire_date ~ '^\d{2}/\d{2}/\d{4}$'
             AND SPLIT_PART(hire_date, '/', 1)::INT > 12
            THEN TO_DATE(hire_date, 'DD/MM/YYYY')
			
		WHEN hire_date ~ '^\d{2}[-/.]\d{2}[-/.]\d{4}$'
		    THEN TO_DATE(hire_date, 'DD/MM/YYYY')

        ELSE NULL END                                                              AS hire_date,

 CASE
        WHEN termination_date IS NULL OR termination_date = ''
            THEN NULL

        WHEN termination_date ~ '^\d{4}-\d{2}-\d{2}$'
            THEN termination_date::DATE

        WHEN termination_date ~ '^\d{2}\.\d{2}\.\d{4}$'
            THEN TO_DATE(termination_date, 'DD.MM.YYYY')

        WHEN termination_date ~ '^\d{2}/\d{2}/\d{4}$'
             AND SPLIT_PART(termination_date, '/', 2)::INT > 12
            THEN TO_DATE(termination_date, 'MM/DD/YYYY')

        WHEN termination_date ~ '^\d{2}/\d{2}/\d{4}$'
             AND SPLIT_PART(termination_date, '/', 1)::INT > 12
            THEN TO_DATE(termination_date, 'DD/MM/YYYY')

        ELSE NULL END                                                             AS termination_date,
		
 CASE 
        WHEN LOWER(TRIM(marital_status)) = 'married' 
	        THEN 'Married'
			
	    WHEN LOWER(TRIM(marital_status)) = 'single'
	        THEN 'Single'
			
	    WHEN LOWER(TRIM(marital_status)) = 'divorced'
	        THEN 'Divorced'
			
	    ELSE 'Unknown' END                                                       AS marital_status,

CASE
        WHEN LOWER(TRIM(education_level)) IN ('bachelor''s', 'bachelors',
		                                      'bachelor','bsc')
			 THEN 'Bachelor''s'
		WHEN LOWER(TRIM(education_level)) IN ('master''s','masters','msc')
		     THEN 'Master''s'
		WHEN LOWER(TRIM(education_level)) IN ('high school','hs')
		     THEN 'High School'
		WHEN LOWER(TRIM(education_level)) IN ('phd','ph.d.')
		     THEN 'PhD'
		ELSE 'Unknown' END                                                       AS education_level,

job_level,

CASE 
        WHEN job_title IS NULL OR LOWER(TRIM(job_title)) IN ('nan','')
             THEN 'Unknown' 
		ELSE TRIM(job_title) END                                                 AS job_title,

CASE 
        WHEN department_id = '99'
		THEN NULL
		
		WHEN department_id = '11' 
		AND(LOWER(TRIM(job_title)) LIKE '%hr%'
		OR LOWER(TRIM(job_title)) LIKE '%human resource%')
		THEN 5
		
		WHEN department_id ~ '^\d+$'
		THEN department_id::INT
		
	    ELSE NULL END                                                            AS department_id,

INITCAP(TRIM(employee_status))                                                   AS employee_status,

LOWER(TRIM(email))                                                               AS employee_email

FROM duplicate_cte1
WHERE row_num = 1),

employee_quality AS (
SELECT 
     *,
      CASE
           WHEN LOWER(employee_status)='active'
		   AND termination_date IS NOT NULL
		   THEN 'conflict-active with termination date'

		   WHEN LOWER(employee_status)='terminated'
		   AND termination_date IS NULL
		   THEN 'conflict_termination without termination date'
		   
		   ELSE 'consistent' END                                                 AS employment_status_quality,

      CASE WHEN EXTRACT(year FROM AGE(NOW(),date_of_birth)) > 80
           THEN 'too old'
		   
           WHEN EXTRACT(year FROM AGE(NOW(),date_of_birth)) < 18
	       THEN 'under age'
		   
	       ELSE 'eligible to work' END                                           AS age_quality_flag,

	 CASE WHEN EXTRACT(YEAR FROM hire_date)> 2025
	      THEN 'Impossible'
		  
		  ELSE 'Possible' END                                                    AS hire_date_quality_flag  

FROM employee_clean
)

SELECT
      employee_id,
	  first_name,
	  last_name,
	  gender,
	  date_of_birth,
	  hire_date,
	  termination_date,
	  marital_status,
	  education_level,
	  job_level,
	  job_title,
	  department_id,
	  employee_status,
	  employee_email,
	  employment_status_quality,
	  age_quality_flag,
	  hire_date_quality_flag

FROM employee_quality


  ON CONFLICT (employee_id) 
    DO UPDATE SET 
        first_name = EXCLUDED.first_name,
        last_name = EXCLUDED.last_name,
        gender = EXCLUDED.gender,
        date_of_birth = EXCLUDED.date_of_birth,
        hire_date = EXCLUDED.hire_date,
        termination_date = EXCLUDED.termination_date,
        marital_status = EXCLUDED.marital_status,
        education_level = EXCLUDED.education_level,
        job_level = EXCLUDED.job_level,
        job_title = EXCLUDED.job_title,
        department_id = EXCLUDED.department_id,
        employee_status = EXCLUDED.employee_status,
        employee_email = EXCLUDED.employee_email,
		employment_status_quality = EXCLUDED.employment_status_quality,
		age_quality_flag = EXCLUDED.age_quality_flag,
		hire_date_quality_flag = EXCLUDED.hire_date_quality_flag;

    --Clear out Table 1 so it stays clean for your next CSV load
TRUNCATE TABLE employee; 
END;
$$;


-- ======================================================
-- 3. HR FACT ETL PROCEDURE
-- ======================================================

CREATE OR REPLACE PROCEDURE automate_hr_fact_records()
LANGUAGE plpgsql
AS $$
BEGIN


INSERT INTO prod_hr_fact (record_id, employee_id, department_id, year, annual_salary, bonus_amount, performance_rating, satisfaction_score,
                          overtime_hours, abscences_days, training_hours, promotion_flag, attrition_flag, work_mode, attrition_quality)



WITH duplicate_cte2 AS (
 SELECT *,
 ROW_NUMBER()OVER(
             PARTITION BY employee_id,year 
			 ORDER BY record_id )                                                                            AS row_num
 FROM fact_hr_records
),

valid_fact_records AS (
SELECT f.*
FROM duplicate_cte2 f
INNER JOIN prod_hr_employee e
ON TRIM(f.employee_id)::INT = e.employee_id
WHERE f.row_num = 1
),

ranked_fact_records AS(
SELECT *,
ROW_NUMBER() OVER(
             PARTITION BY TRIM(employee_id)::INT 
			 ORDER BY TRIM(v.year)::INT DESC,TRIM(v.record_id)::INT DESC)                                    AS latest_row_num
FROM valid_fact_records v
),

fact_clean AS(

SELECT TRIM(record_id)::INT                                                                                  AS record_id,

TRIM(employee_id)::INT                                                                                       AS employee_id,

CASE
    WHEN department_id = '88' THEN NULL
	WHEN department_id ~ '^[0-9]+$' THEN department_id::INT
	ELSE NULL END                                                                                            AS department_id,

year::INT                                                                                                    AS year,

ROUND(REPLACE(REPLACE(REPLACE(annual_salary,'€',''),',',''),'-','')::NUMERIC,2)                              AS annual_salary,

CASE 
    WHEN bonus_amount IN ('nan','NULL') THEN NULL
	WHEN bonus_amount ~'^[0-9]+(\.[0-9]+)?$' THEN ROUND(bonus_amount::NUMERIC,2)
	ELSE NULL END                                                                                            AS bonus_amount,

CASE 
    WHEN performance_rating IN ('nan','N/A','6') THEN NULL
	WHEN performance_rating ~'^[0-9]+(\.[0-9]+)?$' THEN ABS(performance_rating::NUMERIC)
	ELSE NULL END                                                                                            AS performance_rating,

CASE 
    WHEN satisfaction_score IN ('nan','N/A')THEN NULL
	WHEN satisfaction_score ~ '^[0-9]+(\.[0-9]+)?$' THEN ABS(satisfaction_score::NUMERIC)
	ELSE NULL END                                                                                            AS satisfaction_score,

REPLACE(overtime_hours,'-','')::NUMERIC                                                                      AS overtime_hours,

CASE 
    WHEN abscences_days = 'nan'THEN NULL
	ELSE abscences_days::INT END                                                                             AS abscences_days,

CASE
    WHEN training_hours = 'nan' THEN NULL
	ELSE training_hours::INT END                                                                             AS training_hours,

CASE 
    WHEN LOWER(TRIM(promotion_flag)) IN ('y','1','yes','true') THEN 'Yes'
	WHEN LOWER(TRIM(promotion_flag)) IN ('n','false','0','no') THEN 'No'
	ELSE NULL END                                                                                            AS promotion_flag,

CASE 
    WHEN LOWER(TRIM(attrition_flag)) IN ('1','yes','y','true') THEN 'Yes'
	WHEN LOWER(TRIM(attrition_flag)) IN ('0','no','n','false') THEN 'No'
	ELSE NULL END                                                                                            AS attrition_flag,

CASE
    WHEN LOWER(TRIM(work_mode)) = 'hybrid' THEN 'Hybrid'
	WHEN LOWER(TRIM(work_mode)) = 'onsite' THEN 'Onsite'
	WHEN LOWER(TRIM(work_mode)) = 'remote' THEN 'Remote'
	ELSE NULL END                                                                                            AS work_mode,

latest_row_num


FROM ranked_fact_records),

attrition_quality_check AS(
SELECT  
      f.record_id,
	  f.employee_id,
	  f.department_id,
	  f.year,
	  f.annual_salary,
	  f.bonus_amount,
	  f.performance_rating,
	  f.satisfaction_score,
	  f.overtime_hours,
	  f.abscences_days,
	  f.training_hours,
	  f.promotion_flag,
	  f.attrition_flag,
	  f.work_mode,
	  f.latest_row_num,
	  
CASE
    WHEN f.latest_row_num = 1
	     AND e.employee_status = 'Active'
		 AND f.attrition_flag = 'Yes'
	THEN 'REVIEW-Active but attrition is Yes'

	WHEN f.latest_row_num = 1
	     AND e.employee_status = 'Terminated'
		 AND f.attrition_flag = 'No'
	THEN 'REVIEW- Terminated but attrition is No'

	ELSE 'No conflict detected' END                                                                          AS attrition_quality

FROM fact_clean f
INNER JOIN prod_hr_employee e
ON f.employee_id = e.employee_id
)

SELECT
      record_id,
	  employee_id,
	  department_id,
	  year,
	  annual_salary,
	  bonus_amount,
	  performance_rating,
	  satisfaction_score,
	  overtime_hours,
	  abscences_days,
	  training_hours,
	  promotion_flag,
	  attrition_flag,
	  work_mode,
	  attrition_quality

FROM attrition_quality_check

ON CONFLICT (employee_id, year)

DO UPDATE SET
             department_id = EXCLUDED.department_id,
			 annual_salary = EXCLUDED.annual_salary,
			 bonus_amount = EXCLUDED.bonus_amount,
			 performance_rating = EXCLUDED.performance_rating,
			 satisfaction_score = EXCLUDED.satisfaction_score,
			 overtime_hours = EXCLUDED.overtime_hours,
			 abscences_days = EXCLUDED.abscences_days,
			 training_hours = EXCLUDED.training_hours,
			 promotion_flag = EXCLUDED.promotion_flag,
			 attrition_flag = EXCLUDED.attrition_flag,
			 work_mode = EXCLUDED.work_mode,
			 attrition_quality= EXCLUDED.attrition_quality;

TRUNCATE TABLE fact_hr_records;

END;
$$;

