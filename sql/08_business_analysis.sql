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

/*******************************************************************************
FINDING: Attrition Rate Spikes Significantly Among Older Workforce (55+)
********************************************************************************
- Summary: Employee turnover is heavily driven by age. Workers aged 55 and older 
  leave the company at a staggering rate of 28.86%—nearly 10 percentage points 
  higher than any other age demographic.

- Key Data Metrics:
  * Critical Risk Zone (55+): Reaches a peak attrition rate of 28.86%.
  * Stable Middle (25-54): Turnover remains remarkably flat and controlled across 
    prime career years, hovering tightly between 17.59% and 18.65%.
  * Early Career (<25): Sits at 18.99%, indicating standard entry-level churning 
    that is still vastly outpaced by the older demographic.

- Business Takeaway: The company faces a severe retention leak at senior age 
  brackets. This indicates potential systemic issues surrounding retirement 
  incentives, a lack of late-career flexibility, or an aging workforce culture 
  that requires targeted HR intervention.
*******************************************************************************/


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
/*
-=========================================================================================================
- 3. Employee Salary Pay Gap
- Business Question:
- What patterns can be identified in employees Salary?
-=========================================================================================================
*/
-----------------------------------------------------------------------------------------------------------------
-- Gender Pay Equity and Compensation Distribution Analysis

WITH yearly_pay AS (
     SELECT
	     vw.employee_id,
		 vw.gender,
		 d.department_name,
		 f.annual_salary,
		 f.performance_rating
	FROM prod_hr_fact f
	JOIN vw_hr vw
	   ON f.employee_id = vw.employee_id
	JOIN prod_hr_department d
	   ON d.department_id = vw.department_id
	WHERE f.year = 2025
	  AND annual_salary IS NOT NULL
	  AND gender IS NOT NULL
	  AND employee_status = 'Active'
)
SELECT gender,
COUNT(*)                                                       AS head_count,
ROUND(AVG(annual_salary),2)                                    AS avg_salary,
ROUND(PERCENTILE_CONT(0.5) 
   WITHIN GROUP 
        (ORDER BY annual_salary)::NUMERIC,2)                   AS median_salary
FROM yearly_pay
GROUP BY gender 
ORDER BY avg_salary DESC;

-- INVESTIGATION: Gender Pay Equity and Compensation Distribution Analysis
-- ===================================================================================
-- OBSERVATIONS & INSIGHTS:
-- 
-- 1. REPRESENTATION: The organization demonstrates strong demographic balance in overall 
--    headcount, with 4,305 Male employees (50.22%) and 4,268 Female employees (49.78%). 
--    Representation is structurally equitable at the macro level.
--
-- 2. COMPENSATION GAP: An uncontrolled gender pay gap is present across both metrics. 
--    The average salary for Female employees ($63,762.86) is 7.56% lower than Male employees 
--    ($68,975.84). This variance is mirrored in the median values, where the Female median 
--    ($53,226.05) trails the Male median ($57,329.62) by 7.16%.
--
-- 3. DISTRIBUTION SKEW: For both groups, the average salary is noticeably higher than the 
--    median (+$11.6k for men, +$10.5k for women). This confirms that compensation is 
--    highly skewed by top earners or executive-level salaries in both demographics.
--
--   RECOMMENDATION: Because headcount is evenly split, the 7.56% pay gap suggests 
-- a potential "opportunity gap" rather than unequal base pay for identical roles. We should 
-- investigate if Male employees are disproportionately concentrated in higher-paying departments 
-- (like Engineering/Sales) or senior leadership roles.


------------------------------------------------------------------------------------------------------------
---Comparing Salary Within each department----

WITH yearly_pay AS (
     SELECT
	     vw.employee_id,
		 vw.gender,
		 COALESCE(d.department_name,'Unknown')          AS department_name,
		 f.annual_salary,
		 f.performance_rating
	FROM prod_hr_fact f
	JOIN vw_hr vw
	   ON f.employee_id = vw.employee_id
	LEFT JOIN prod_hr_department d
	   ON d.department_id = vw.department_id
	WHERE f.year = 2025
	  AND annual_salary IS NOT NULL
	  AND gender IS NOT NULL
	  AND employee_status = 'Active'
)
SELECT
 department_name,
 gender,
 COUNT(*)                                             AS head_count,
 ROUND(AVG(annual_salary),2)                          AS avg_salary,
 ROUND(
  PERCENTILE_CONT(0.5) 
    WITHIN GROUP (ORDER BY annual_salary)::NUMERIC,2) AS median_salary
FROM yearly_pay
GROUP BY department_name, gender
ORDER BY department_name, gender;


-- KEY FINDINGS & OBSERVATIONS (VERIFIED):
--
-- 1. MACRO VS. MICRO REALITY: While macro analysis highlights a company-wide ~7.5% pay gap, 
--    the department breakdown reveals that this variance is heavily driven by Sales (our 
--    highest-volume team) and Product, where men out-earn women by over $5,242 and $5,726 
--    respectively.
--
-- 2. THE ENGINEERING REVELATION: Engineering demonstrates a critical structural anomaly. 
--    Women outnumber men in headcount (1,013 to 938), yet the Median Pay Gap sits at a 
--    staggering $6,336 in favor of men. This confirms an "Opportunity Gap"—women are successfully 
--    hired into the department but remain heavily concentrated in junior, lower-paying tracks.

-- RECOMMENDATION: HR should avoid applying generalized compensation adjustments. Instead, execute 
-- targeted internal equity audits within Engineering and Product to analyze why women are missing 
-- from upper-salary bands, investigate career tracks within Finance, and evaluate commission 
-- structures within Sales.


---------------------------------------------------------------------------------------------------------
--department pct gap vs male---
WITH dept_stats AS (
     SELECT
	      COALESCE(d.department_name,'Unknown')                                                       AS department_name,
		  AVG(f.annual_salary) FILTER( WHERE vw.gender = 'Female' AND employee_status ='Active')      AS female_avg,
		  AVG(f.annual_salary) FILTER(WHERE vw.gender = 'Male' AND employee_status = 'Active')        AS male_avg,
		  COUNT(*) FILTER(WHERE vw.gender = 'Female' AND employee_status ='Active')                   AS female_count,
		  COUNT(*) FILTER(WHERE vw.gender = 'Male' AND employee_status = 'Active')                    AS male_count
	FROM prod_hr_fact f
	JOIN vw_hr vw
	ON vw.employee_id = f.employee_id
	LEFT JOIN prod_hr_department d
	ON vw.department_id = d.department_id
	WHERE f.year = 2025
	  AND f.annual_salary IS NOT NULL
	  AND vw.employee_status = 'Active'
	GROUP BY d.department_name
		  )
SELECT department_name,
       female_count,
	   male_count,
	   ROUND(female_avg,2)                                                      AS female_avg,
	   ROUND(male_avg,2)                                                        AS male_avg,
	   ROUND(
	   ((male_avg - female_avg)/NULLIF(male_avg, 0)) * 100,2)                   AS pct_gap_vs_male
FROM dept_stats
ORDER BY pct_gap_vs_male DESC;

/********************************************************************************
- Summary: A baseline gender wage gap persists across almost all core corporate 
  departments, with female employees earning less on average than males in 10 out 
  of 11 categories. Technical and core business operations show the widest deficits.

- Key Metrics Breakdown:
  * Widest Wage Gaps (Deficit): 
    - Engineering exhibits the largest gap at 11.69% ($60,622.17 female avg 
      vs. $68,650.16 male avg), despite having the largest combined workforce (1,971).
    - Research & Development follows closely with a 9.49% wage gap.
    - Operations shows a prominent 8.45% disparity.
  * Moderated Wage Gaps: 
    - Sales, Product, and Customer Support cluster closely between 7.55% and 7.67%.
  * Most Equitable Known Brackets: 
    - Marketing (4.44%), Legal (2.90%), Finance (2.66%), and Human Resources (2.42%) 
      demonstrate the tightest, most equitable distributions.
  * Outlier Segment (Unknown): 
    - The small "Unknown" bucket (29 total employees) is a complete inversion, 
      where female average salaries lead males by 29.62%.

- Strategic Conclusion: Remediation efforts should be heavily prioritized toward 
  the highly populated, highly technically demanding technical pipelines—specifically 
  Engineering and R&D—where systemic compensation adjustments will yield the highest 
  impact on overall corporate equity.

*******************************************************************************/

----------------------------------------------------------------------------------------------
-- GENDER PAY GAP & HEADCOUNT BY JOB LEVEL---
WITH manager_level AS(
SELECT
   vw.employee_id,
   vw.gender,
   vw.job_level,
   f.annual_salary
FROM prod_hr_fact f
LEFT JOIN vw_hr vw
 ON f.employee_id = vw.employee_id
WHERE f.year = 2025
AND annual_salary IS NOT NULL
AND gender IS NOT NULL
AND employee_status = 'Active'
)
SELECT
   job_level,
   gender,
   COUNT(*)                                                          AS head_count,
   ROUND(AVG(annual_salary),2)                                       AS avg_salary,
   ROUND(
   PERCENTILE_CONT(0.5)
       WITHIN GROUP (ORDER BY annual_salary)::NUMERIC,2)             AS median_salary
FROM manager_level
GROUP BY job_level, gender
ORDER BY job_level, gender;
/*
=============================================================================
   1. Consistent Pay Disparity (~6.3% – 7.7%):
      Male employees earn higher average and median salaries across all 6 job 
      levels. The percentage gap starts at 7.7% at Entry-Level (~$3.1K) and 
      narrows slightly to 6.3% at Director (~$8.5K), before widening to 7.3% 
      at the Executive level (~$14.0K).

   2. Near-Equal Gender Representation:
      Headcount is closely balanced across the hierarchy (approx. 50/50 split), 
      including at the Executive level (80 Female vs. 73 Male). The widest 
      representation gap is at the Director level (46.8% Female vs. 53.2% Male).

   3. Mean vs. Median Alignment:
      Average and median salaries track closely within every group, confirming 
      the pay gap is systemic across bands rather than skewed by outliers.
   ============================================================================ */

------------------------------------------------------------------------------------------------


-- Gender Pay Gaps by Department and Job Level--


WITH job_dept_stats AS (
     SELECT
	      COALESCE(d.department_name,'Unknown')                                                       AS department_name,
		  job_level,
		  AVG(f.annual_salary) FILTER( WHERE vw.gender = 'Female' AND employee_status ='Active')      AS female_avg,
		  AVG(f.annual_salary) FILTER(WHERE vw.gender = 'Male' AND employee_status = 'Active')        AS male_avg,
		  COUNT(*) FILTER(WHERE vw.gender = 'Female' AND employee_status ='Active')                   AS female_count,
		  COUNT(*) FILTER(WHERE vw.gender = 'Male' AND employee_status = 'Active')                    AS male_count
	FROM prod_hr_fact f
	JOIN vw_hr vw
	ON vw.employee_id = f.employee_id
	LEFT JOIN prod_hr_department d
	ON vw.department_id = d.department_id
	WHERE f.year = 2025
	  AND f.annual_salary IS NOT NULL
	  AND vw.employee_status = 'Active'
	GROUP BY d.department_name, job_level
		  )
SELECT department_name,
       job_level,
	   ROUND(female_avg,2)                                                          AS female_avg,
	   female_count,
	   ROUND(male_avg,2)                                                            AS male_avg,
	   male_count,
	   ROUND(
	   ((male_avg - female_avg)/NULLIF(male_avg, 0)) * 100,2)                       AS pct_gap_vs_male
FROM job_dept_stats
ORDER BY pct_gap_vs_male DESC;
	     
--KEY FINDINGS:
--1. Maximum Disparity (Male Lead): 
   -- Found in Research & Development (Executive level). 
   -- Female Avg: 133,068.09 | Male Avg: 192,645.20
   -- Percentage Gap: 30.93%

--2. Systematic Disparities:
   -- Engineering: Extends across all 6 job levels, maintaining a highly uniform pay gap tightly bound between 10.00% and 11.89%.
   -- Sales: Extends across all 5 standard job levels, ranging between a 9.16% gap (Director) and a 12.63% gap (Executive).

--3. Inverse Pay Disparities (Female Lead):
   -- Found in only 6 of the 65 segments (9.2%), appearing mostly at higher management or executive tiers:
     --Unknown (Manager): -6.78%
     --Human Resources (Executive): -3.06%
     --Legal (Manager): -2.97%
     --Customer Support (Director): -2.72%
     --Marketing (Executive): -1.89%
     --Operations (Executive): -1.68%


--------------------------------------------------------------------------------------------------------------------------
--Salary Compression Across All Job Levels--
WITH dataset_cutoff AS (
    SELECT GREATEST(MAX(hire_date), COALESCE(MAX(termination_date), MAX(hire_date))) AS max_date
    FROM vw_hr
),
employee_tenure AS (
    SELECT 
        v.job_level,
        f.annual_salary,
        EXTRACT(YEAR FROM AGE(COALESCE(v.termination_date, dc.max_date), v.hire_date))::NUMERIC AS tenure_years
    FROM vw_hr v
	JOIN prod_hr_fact f
	 ON v.employee_id = f.employee_id
    CROSS JOIN dataset_cutoff dc
    WHERE f.annual_salary IS NOT NULL
)
SELECT 
    job_level,
    COUNT(*) AS total_employees,
    ROUND(AVG(tenure_years), 1) AS avg_tenure_years,
    ROUND(AVG(annual_salary), 2) AS avg_salary,
    -- CORR(y, x) calculates the Pearson correlation coefficient
    ROUND(CORR(annual_salary, tenure_years)::NUMERIC, 3) AS tenure_salary_correlation
FROM employee_tenure
GROUP BY job_level
ORDER BY tenure_salary_correlation ASC;
/*******************************************************************************
FINDING: Severe Salary Compression Across All Job Levels
********************************************************************************
- Summary: New hires start at almost the exact same salary as long-tenured 
  employees within the same role tier. Longevity provides zero financial advantage.

- The Evidence (Near-Zero Correlation): 
  * Statistically, job tenure has less than a 10% impact on salary. 
  * While a healthy pay scale has a correlation of 0.40+, the data shows 
    an extreme flatline ranging from 0.058 to 0.096 across all tiers.
  * Directors are hit the hardest (0.058 correlation), showing the flatest 
    pay growth despite an average tenure of 5.1 years.
*******************************************************************************/
--------------------------------------------------------------------------------------------------------------------------

--OVERTIME VS SATISFACTION SCORE BY DEPARTMENTS---

SELECT 
    COALESCE(department_name,'Unknown')   AS department_name,
    COUNT(vw.*) AS total_employees,
    ROUND(AVG(f.overtime_hours)::NUMERIC, 1) AS avg_overtime_hours,
    ROUND(AVG(f.satisfaction_score)::NUMERIC, 2) AS avg_satisfaction,
    ROUND(CORR(f.satisfaction_score, f.overtime_hours)::NUMERIC, 3) AS overtime_satisfaction_correlation
FROM prod_hr_fact f
JOIN vw_hr vw
  ON f.employee_id = vw.employee_id
LEFT JOIN prod_hr_department d
  ON d.department_id = vw.department_id
WHERE overtime_hours IS NOT NULL 
  AND satisfaction_score IS NOT NULL
GROUP BY department_name
ORDER BY overtime_satisfaction_correlation ASC;

/*******************************************************************************
Overtime Consistently Erodes Employee Satisfaction Across All Departments
********************************************************************************
- Summary: The negative impact of overtime is universal. It is not just driven 
  by high-stress teams like Sales or Support; every single department exhibits 
  a negative correlation between overtime hours and satisfaction.

- Key Data Metrics:
  * Pure Negative Trend: All 11 tracked segments show a negative correlation, 
    proving that as overtime hours increase, satisfaction drops everywhere.
  * Toxic Baselines (Support & Sales): Customer Support (211.0 avg hours) and 
    Sales (190.3 avg hours) endure massive overtime loads, dragging their 
    satisfaction scores down to the absolute lowest in the company (2.51 and 2.64).
  * High Sensitivity: Even in departments with light overtime, like Finance 
    (70.3 hours) and Legal (55.2 hours), extra hours sharply damage morale 
    (-0.153 and -0.146 correlation).

- Business Takeaway: Overtime is a company-wide culture issue, not an isolated 
  departmental problem. Burnout directly suppresses satisfaction across the board.
*******************************************************************************/
----------------------------------------------------------------------------------------------------------------------
--TRAINING HOURS VS. PERFORMANCE RATING BY DEPARTMENT---

SELECT 
   COALESCE(d.department_name,'Unknown')                              AS department_name,
   COUNT(vw.*)                                                        AS total_employees,
   ROUND(
   AVG(f.training_hours)::NUMERIC,1)                                  AS avg_training_hours,
   ROUND(
    AVG(f.performance_rating)::NUMERIC,2
   )                                                                  AS avg_performance_rating,
   ROUND(CORR(f.training_hours, performance_rating)::NUMERIC,3)       AS training_hours_performance_correlation
FROM prod_hr_fact f
JOIN vw_hr vw
  ON vw.employee_id = f.employee_id
LEFT JOIN prod_hr_department d
 ON d.department_id = vw.department_id
WHERE f.training_hours IS NOT NULL 
 AND f.performance_rating IS NOT NULL

GROUP BY department_name
ORDER BY training_hours_performance_correlation ASC;


/* ============================================================================
   TRAINING HOURS VS. PERFORMANCE RATING BY DEPARTMENT
   ============================================================================
   1. Zero Within-Department Correlation (-0.027 to +0.016):
      Across all 10 named departments, correlation coefficients sit right around 
      0.00. Within any single team, logging more training hours does not 
      linearly translate to higher individual performance ratings.

   2. Strong Macro Trend Between Departments:
      Despite zero individual-level correlation, department-wide averages move 
      together. Teams with higher average training hours—such as HR (16.5 hrs, 
      3.42 rating), Legal (16.2 hrs, 3.45 rating), and Engineering (15.9 hrs, 
      3.38 rating)—consistently score higher than low-training teams like 
      Customer Support (7.1 hrs, 2.94 rating) and Sales (8.2 hrs, 3.01 rating).

   3. "Unknown" Department Anomaly (+0.345):
     The Unknown department has a correlation coefficient of 0.345, which is
     considerably higher than the coefficients recorded in the other departments.
     This indicates a positive relationship between training hours and performance ratings
     within this group. In other words, higher training hours tend to be associated with higher 
     performance ratings in this group.

     However, this department contains only 108 employees, compared with considerably larger 
     employee populations in several other departments.
   ============================================================================ */

-----------------------------------------------------------------------------------------------------------------
--OVERTIME HOURS VS PERFORMANCE RATING BY DEPARTMENT--

SELECT COALESCE(d.department_name, 'Unknown')            AS department_name,
COUNT(VW.*)                                              AS total_employees,
ROUND(
AVG(f.performance_rating)::NUMERIC,2)                    AS avg_performance,
ROUND(
AVG(f.overtime_hours)::NUMERIC,1)                        AS avg_overtime,
ROUND(
CORR(f.performance_rating,f.overtime_hours)::NUMERIC,3)  AS overtime_vs_performance_corr
FROM prod_hr_fact f
JOIN vw_hr vw
  ON f.employee_id = vw.employee_id
LEFT JOIN prod_hr_department d
  ON d.department_id = vw.department_id
WHERE f.performance_rating IS NOT NULL
 AND f.overtime_hours IS NOT NULL

 GROUP BY department_name
 ORDER BY  overtime_vs_performance_corr ASC;
/*
================================================================================
DEPARTMENTAL OVERTIME VS. PERFORMANCE CORRELATION 
================================================================================

KEY OBSERVATIONS FROM THE RESULTS:
1. Near-Zero Correlation Within All Named Departments:
   - Across the 10 named departments, overtime_vs_performance_corr ranges from
     -0.025 (Finance) to 0.048 (Operations).
   - Because every value is close to 0, there is virtually no linear relationship
     between an employee's overtime hours and performance score within any named
     department.

2. Exception in the "Unknown" Group:
   - The "Unknown" group (117 employees) shows a moderate negative correlation of
     -0.383, meaning higher overtime is associated with lower performance scores
     within those unmapped records.
   - Because this group represents records without a matched department and has a
     smaller headcount than named departments, it stands apart from the rest of
     the table.

3. Departmental Averages (Group-Level Comparison Only):
   - Highest avg_overtime: Customer Support (211.1, avg_performance: 2.94) and
     Sales (190.2, avg_performance: 3.01).
   - Lowest avg_overtime: Human Resources (50.5, avg_performance: 3.41) and
     Legal (55.0, avg_performance: 3.45).
   - While departments with higher average overtime show lower average performance
     at the group level, employee-level correlations inside each named department
     remain near zero.
================================================================================
*/















