/*
=================================================================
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
--=====================================
-- 1. KEY PERFORMANCE INDICATORS--	 
--=====================================                     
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


-- ======================================================
-- 2. EMPLOYEE ATTRITION ANALYSIS
-- Business Question:
-- What patterns can be identified in employee attrition?
-- ======================================================

----------------------------------------------------------------------------------------------------------------------------

----Department by attrition rate, Total employees, Active and terminated employees--


SELECT 
       COALESCE(d.department_name,'Unknown')                                           AS department,
	   
	   COUNT(*)                                                                        AS Total_employees,
	   
	   COUNT(*) FILTER(WHERE v.employee_status = 'Active')                               AS Active_employees,
	   
	   COUNT(*) FILTER(WHERE v.employee_status = 'Terminated')                           AS Terminated_employees,
	   
	   ROUND(
	   COUNT(*) FILTER(WHERE v.employee_status = 'Terminated')::NUMERIC/
	   NULLIF(COUNT(*),0)*100,2)                                                       AS Attrition_rate

FROM vw_hr v
LEFT JOIN prod_hr_department d
ON v.department_id = d.department_id
GROUP BY COALESCE(d.department_name,'Unknown')
ORDER BY Attrition_rate DESC;

-- Customer Support, sales and Unknown department are the Top 3 departments with the Highest attrition Rate which exceeds the Overall attrition--
-- In which Customer service and Sales has 33.76% and 31.97% attrition rate respectively--
-- This means that, these 3 departments is having increased of employees leaving--
-- Also the Legal department has the lowest Attrition Rate in all the departments, amounting to only 7.76% of the attrition rate--

------------------------------------------------------------------------------------------------------------------------------------
---Gender Attrition Analysis---
SELECT 
      gender,
      ROUND(
	   COUNT(*) FILTER(WHERE employee_status = 'Terminated')::NUMERIC/
	   NULLIF(COUNT(*),0)*100,2)                                                       AS attrition_rate

FROM vw_hr
GROUP BY gender
ORDER BY attrition_rate DESC;

--Note: Attrition is consistent across genders (Male: 18.67% vs. Female: 18.41%), showing no significant gender disparity in employee turnover.

---------------------------------------------------------------------------------------------------------------------------------------------

--Age Bucket Attrition Analysis--
 SELECT 
      CASE
        WHEN 
		  EXTRACT(year FROM AGE(NOW(),date_of_birth)) <25
		  THEN '<25'

		 WHEN 
		   EXTRACT(year FROM AGE(NOW(),date_of_birth))
		   BETWEEN 25 AND 34 
		   THEN '25-34'

		 WHEN
		   EXTRACT(year FROM AGE(NOW(),date_of_birth))
		   BETWEEN 35 AND 44
		   THEN '35-44'

		 WHEN
		   EXTRACT(year FROM AGE(NOW(),date_of_birth))
		   BETWEEN 45 AND 54
		   THEN '45-54'

		 ELSE '55+' END                                                         AS Age_bucket,

		 ROUND(
		 COUNT(*) FILTER(WHERE employee_status = 'Terminated')::NUMERIC/
		 NULLIF(COUNT(*),0)*100,2)                                                 AS attrition_rate

FROM vw_hr
GROUP BY Age_bucket
ORDER BY attrition_rate DESC

-- Employee turnover is heavily driven by age. Workers aged 55 and older leave the company at a staggering rate of 28.86% nearly 10 percentage points higher than any other age demographic.
-- Critical Risk Zone (55+): Reaches a peak attrition rate of 28.86%.
-- Stable Middle (25-54): Turnover remains remarkably flat and controlled across prime career years, hovering tightly between 17.59% and 18.65%.
-- Early Career (<25): Sits at 18.99%, indicating standard entry-level churning that is still vastly outpaced by the older demographic.
/*
-- Business Takeaway: The company faces a severe retention leak at senior age brackets. This indicates potential systemic issues surrounding retirement incentives, 
a lack of late-career flexibility, or an aging workforce culture that requires targeted HR intervention.
*/

-------------------------------------------------------------------------------------------------------------------------------

---Tenure Bucket vs Attrition Rate and pct of Total departure-----
WITH dataset_cutoff AS (
    SELECT GREATEST(MAX(hire_date), MAX(termination_date)) AS max_date
    FROM vw_hr
),
employee_tenure AS(
 SELECT 
        r.*,
        EXTRACT(YEAR FROM AGE(COALESCE(r.termination_date, dc.max_date), r.hire_date))::int AS tenure_years
    FROM vw_hr r
    CROSS JOIN dataset_cutoff dc)

SELECT 
      CASE
	     WHEN tenure_years < 1 THEN 'less than 1 Year'

		 WHEN tenure_years BETWEEN 1 AND 2 THEN '1 - 2 Years'

		 WHEN tenure_years BETWEEN 3 AND 5 THEN '3 - 5 Years'

		 WHEN tenure_years BETWEEN 6 AND 10 THEN '6 - 10 Years'

		 ELSE '10+ Years'  END                                                                      AS tenure_bucket,

COUNT(*)                                                                                            AS Total_employees,

COUNT(*) FILTER(WHERE employee_status = 'Terminated')                                               AS Departures,

ROUND(
	COUNT(*) FILTER(WHERE employee_status = 'Terminated')::NUMERIC
	/ NULLIF(COUNT(*),0)*100,2)                                                                     AS attrition_rate_pct,

    ROUND(
        COUNT(*) FILTER (WHERE employee_status = 'Terminated')::NUMERIC 
        / NULLIF(SUM(COUNT(*) FILTER (WHERE employee_status = 'Terminated')) OVER (), 0) * 100, 
        2
    )                                                                                               AS pct_of_total_departures


FROM employee_tenure
GROUP BY tenure_bucket
ORDER BY attrition_rate_pct DESC;

 
--KEY OBSERVATION (TENURE ATTRITION):
-- Attrition is heavily front-loaded: 58.28% of all departures happen within the first 2 years.
--New hires (< 1 Year) face a critical 79.97% attrition rate (567/709 employees), pointing to onboarding or hiring-fit gaps.
-- Retention stabilizes significantly after Year 2, dropping to 13.31% (3–5 Yrs), 10.79% (6–10 Yrs), and 4.05% (10+ Yrs).


-------------------------------------------------------------------------------------------------------------------------------------

-- INVESTIGATION: Identifying Onboarding Bottlenecks Via First-Year Attrition by Department

WITH dataset_cutoff AS (
      SELECT GREATEST(MAX(hire_date),MAX(termination_date))                                        AS max_date
	  FROM vw_hr
),
first_year_employees AS (
SELECT v.*,
       EXTRACT(YEAR FROM AGE(COALESCE(v.termination_date,dc.max_date), v.hire_date))::INT          AS  tenure_years
FROM vw_hr v
CROSS JOIN dataset_cutoff dc
WHERE EXTRACT(YEAR FROM AGE(COALESCE(v.termination_date,dc.max_date), v.hire_date))::INT < 1
)
SELECT COALESCE(department_name, 'Unknown')                                                       AS department_name,
   COUNT(*)                                                                                       AS first_year_employees,
   COUNT(*) FILTER(WHERE employee_status = 'Terminated')                                          AS first_year_departures,
   ROUND(
   COUNT(*) FILTER(WHERE employee_status = 'Terminated')::NUMERIC/
   NULLIF(COUNT(*),0)*100,
   2
   )                                                                                              AS first_year_attrition_rate_pct,

    ROUND(
        COUNT(*) FILTER (WHERE employee_status = 'Terminated')::NUMERIC 
        / NULLIF(SUM(COUNT(*) FILTER (WHERE employee_status = 'Terminated')) OVER (), 0) * 100, 
        2
    ) AS share_of_all_first_year_exits_pct

 FROM first_year_employees f
 LEFT JOIN prod_hr_department d
 ON d.department_id = f.department_id
 GROUP BY COALESCE(department_name, 'Unknown')
 ORDER BY first_year_attrition_rate_pct DESC;

-- KEY FINDINGS & OBSERVATIONS:
-- 1. RISK CONCENTRATION: First-year employee turnover is a critical operational crisis heavily 
--    concentrated within Sales and Customer Support. Combined, these two departments account 
--    for 56.62% of all company-wide first-year exits (321 out of 566 total departures).
--
-- 2. CRITICAL BOTTLENECK: Both Customer Support and Sales exhibit unsustainable first-year 
--    attrition rates exceeding 90% (91.46% and 90.48% respectively). This indicates a severe 
--    disconnect during the recruitment process, early training alignment, or immediate floor culture.
--
-- 3. BENCHMARK COMPARISON: In contrast, more technical business segments show significantly stronger 
--    early-tenure stability, with Research & Development demonstrating the lowest first-year 
--    attrition rate at 53.85%.
--
-- RECOMMENDATION: Strategic HR interventions should bypass general company-wide policy changes and 
-- prioritize immediate audits of the hiring criteria, workload, and onboarding pipelines specifically 
-- within the Sales and Customer Support teams.
----------------------------------------------------------------------------------------------------------


















