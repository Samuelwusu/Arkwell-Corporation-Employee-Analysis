/*
PURPOSE:
This script contains SQL queries used to analyse the cleaned
and transformed HR production datasets.

The analysis focuses on identifying workforce patterns,
examining HR indicators, and generating insights that can
support evidence-based business decisions.

DATA SOURCE:
1. prod_hr_employee
2. prod_hr_department
3. prod_hr_fact
NOTE: A view was created called (vw_hr), this view is created in purpose of 
only selecting employees that can be confirmed for variuos employee analysis.
=========================================================
*/

--CREATING VIEW FOR NECESSARY EMPLOYEE LEVEL ANALYSIS--
CREATE VIEW vw_hr AS(

WITH current_record AS (
                        SELECT f.*,
						ROW_NUMBER()OVER
						  (PARTITION BY f.employee_id 
						     ORDER BY f.year DESC, f.record_id DESC)               AS rn
						FROM prod_hr_fact f
)
  SELECT e.employee_id,
         e.date_of_birth,
		 e.hire_date,
		 e.termination_date,
		 e.gender,
		 e.job_level,
         e.employee_status,
	   e.employment_status_quality,
	   e.age_quality_flag,
	   e.hire_date_quality_flag,
	   r.year,
       r.attrition_flag,
	   r.attrition_quality,
	   r.department_id
	   
  FROM prod_hr_employee e
  JOIN current_record r
  ON e.employee_id = r.employee_id
WHERE 
    r.rn = 1

      AND e.employment_status_quality = 'consistent'

      AND e.age_quality_flag = 'eligible to work'

      AND e.hire_date_quality_flag = 'Possible'

      AND r.attrition_quality = 'No conflict detected')


----------------------------------------------------------------------------------------------------------------------------

--KEY PERFORMANCE INDICATORS--	 
                     
SELECT
      COUNT(*)                                                                         AS Total_confirmed_employees,
	  
	  COUNT(*) FILTER (WHERE employee_status = 'Active')                               AS Active_employees,

	  COUNT(*) FILTER (WHERE employee_status = 'Terminated')                           AS Terminated_employees,

	    ROUND(
        COUNT(*) FILTER (WHERE employee_status = 'Terminated')::NUMERIC 
        / NULLIF(COUNT(*), 0) * 100, 
        2
    )                                                                                  AS attrition_rate_pct,

		  ROUND(AVG(EXTRACT(year FROM AGE(NOW(),date_of_birth))))                                                    AS Average_age,
	  
	  MAX(EXTRACT(year FROM AGE(NOW(),date_of_birth)))                                                           AS Max_age,
	  
	  COUNT(*) FILTER(WHERE gender = 'Male')                                                                     AS Total_male_employees,
	  COUNT(*) FILTER(WHERE gender = 'Female')                                                                   AS Total_female_employees,

	  ROUND(AVG(EXTRACT(YEAR FROM AGE(COALESCE(termination_date, '2025-12-31'::DATE), hire_date)))::NUMERIC, 1) AS avg_tenure_years
	  
FROM vw_hr

--Total confirmed employees are 10613--
--Total Active employees are 8645--
--Total Terminated employees are 1968--
-- Attrition Rate is 18.54%--
-- The oldest worker is 69 years Old--
-- The Average Age of the working force is 34 years--
-- Average Tenure for employee is 4.4 years--
