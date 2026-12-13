# Arkwell-Corporation-Employee-Analysis
End-to-end SQL employee data ETL(Extract load and Transform) Automation pipeline and analysis using PostgreSQL, including data cleaning, exploratory data analysis, and employee insights.
Arkwell builds and sells software to business customers across Europe.
Engineering, Product, and R&D in Munich develop the product. Sales(Berlin) and Marketing(London)
bring in revenue, and Customer Support(Dublin) looks after customers. Operations(Warsaw), Finance(Frankfurt),
Legal(London), and HR(Berlin) run the business.

## Project Overview
Employees are the most crucial aspect of a company, and knowing the wellbeing and employee insight is very important 
to help necessary decisions to help a company thrive in its competitive environment.
As a Human Resource Analyst, I am tasked to Automate ETL(Extract Transform and load) pipeline for yearly employees records
and Analyse key employee metrics to find insights about employees data at Arkwell Corporation.

Note: This project have 3 tables. employee table(Dimension table), department table(Dimension table) and record table(fact table) 


## Objectives

* Clean, Prepare and Automate pipeline for yearly employees records
* Analyse employee attrition rate and attrition drivers
* Analyse employees pay gap and pay gap drivers
* Analyse employees work satisfaction and satisfaction drivers

## Key Questions Answered
1. What is the attrition rate and what are the key factors driving attrition ?
2. Is there pay gap between genders?
3. Does overtime affect employees satisfaction and performance ?



#Dataset Overview

This dataset supports the HR Data Pipeline project, tracking employee demographics, company
 department structures, and annual HR metrics. The architecture follows a traditional data
 warehousing pattern: Raw Files → Staging Tables → Cleaned Production Tables.



## Data Architecture & Pipeline Summary

The data flows through an automated cleaning pipeline to ensure data quality, handle missing 
values, and enforce type consistency before reaching the production layer.


|Logic / Entity	    | Raw Source File	|Staging Table (SQL) |	Production Table (Cleaned)     |Pipeline Process              |
|-------------------|-------------------|--------------------|---------------------------------|------------------------------|
|Employee Dimension | dim_employee	| employee	     |  prod_hr_employee	       | Deduplication,               |
|                   |                   |                    |                                 |  formatting,                 |
|                   |                   |                    |                                 |  null-handling               |
|                   |                   |                    |                                 |                              |
|Department         | dim_department	| department	     |  prod_hr__department	       | Standardizing names,         |
|Dimension          |                   |                    |                                 |     resolving hierarchies    |
|                   |                   |                    |                                 |                              |
|HR Records  Fact   | fact_hr_records	| fact_hr_records    |  prod_hr_fact	               | Aggregating metrics,         |
|                   |                   |                    |                                 |  enforcing integrity keys    |



## Entity-Relationship Diagram (ERD)

The production tables are designed using a classic Star Schema, where the central fact table
 connects to the surrounding dimension tables via explicit Foreign Key constraints.

<img width="591" height="426" alt="diagram" src="https://github.com/user-attachments/assets/da012216-32a0-40da-9470-7157f30f0bbe" />


  


## Detailed Schema & Data Dictionary

### 1. Employee Dimension (prod_hr_employee)

* Source: Dim_employee (Raw) → employee (Staging)
* Description: Contains master records of employee personal and professional attributes.

| Column Name               | Data Type    | key/Constraint  |  Description                                                 |
|---------------------------|--------------|-----------------|--------------------------------------------------------------|
| Employee_id               | Integer      | Primary Key     | Unique identifier for each employee                          |
| first_name                | VARCHAR(50)  | None            | Employees first name                                         |
| last_name                 | VARCHAR(50)  | None            | Employees last name                                          |
| gender                    | VARCHAR(50)  | None            | employees gender                                             |
| date_of_birth             | DATE         | None            | employees date of birth                                      |
| hire_date                 | DATE         | None            | Date employee was hired                                      |
| termination_date          | Date         | None            | Date employee left the Firm                                  |
| marital_status            | VARCHAR(50)  | None            | Identifies employees marital status                          |
| education_level           | VARCHAR(50)  | None            | Identifies employees Educational level                       |
| job_level                 | VARCHAR(50)  | None            | Identifies employees job Level (eg.Entry Level)              |
| job_title                 | VARCHAR(50)  | None            | Identifies employees job title                               |
| department_id             | INT          | FOREIGN KEY     | Identifies employees department                              |
| employee_status           | VARCHAR(50)  | None            | Identifies if employee is Active or Terminated               |
| employee_email            | VARCHAR(50)  | None            | It contains employees email                                  |
| employement_status_quality| VARCHAR(20)  | None            | It explain if employee status and termination date contradict|
| age_quality_flag          | VARCHAR(100) | None            | It flags employee age eligibility to work.                   |
| hire_date_quality_flag    | VARCHAR(100) | None            | It flags hire date if is possible or not.                    |
 



### 2. Department Dimension (prod_hr__department)

* Source: dim_department (Raw) → department (Staging)
* Description: Contains operational data regarding organizational structures and business units.

| Column Name              | Data Type    | Key/ Constraint |  Description                                         |
|--------------------------|--------------|-----------------|------------------------------------------------------|
| department_id            | INT          | Primary Key     |  Unique identifier for each department               |
| department_name          | VARCHAR(50)  | None            |  Name of department                                  |
| division                 | VARCHAR(50)  | None            |  Categorizes the department by its business function |
| location                 | VARCHAR(50)  | None            |  location of the department across Europe            |
| budget                   | NUMERIC(12,2)| None            |  budget for each department                          |
| manager_name             | VARCHAR(50)  | None            |  Contains Manager for each department                |
| Cost_center              | VARCHAR(50)  | None            |  Internal cost-center code                           |




### 3. HR Records Fact Table (prod_hr_fact)

• Source: fact_hr_records (Raw) → fact_hr_records (Staging)
• Description: Tracks yearly metrics, performance indicators, and historical transactions for each employee.

| Column Name              | Data Type    | Key/ Constraint | Description                                                                          |
|--------------------------|--------------|-----------------|--------------------------------------------------------------------------------------|
| record_id                | INT          | Primary Key     | Unique record identifier for employees yearly records                                |
| employee_id              | INT          | Foreign Key     | employee_id from prod_hr_employee                                                    |
| department_id            | INT          | Foreign Key     | department_id from prod_hr_department                                                |
| year                     | INT          | None            | Calendar year of the record (2022–2025)                                              |
| annual_salary            | NUMERIC      | None            | Gross annual salary that year (EUR)                                                  |
| bonus_amount             | NUMERIC      | None            | Annual bonus (EUR)                                                                   |
| performance_rating       | NUMERIC      | None            | Rate employees annual performance 1–5 scale (5 = highest)                            |
| satisfaction_score       | NUMERIC      | None            | satisfaction score for employees 1–5 scale (5 = highest)                             |
| overtime_hours           | NUMERIC      | None            | Total overtime hours that year                                                       |
| absence_days             | INT          | None            | Days absent that year                                                                |
| training_hours           | INT          | None            | Training hours completed that year                                                   |
| promotion_flag           | VARCHAR(3)   | None            | Whether the employee was promoted that year                                          | 
| attrition_flag           | VARCHAR(3)   | None            | Whether the employee left the company in that year                                   |
| work_mode                | VARCHAR(10)  | None            | Where the employee work from. eg(Remote, Hybrid)                                     |
| attrition_quality        | VARCHAR(100) | None            | It checks whether attrition_flag contradict with prod_hr_employee(employment_status) | 

####  Note:
To guarantee data integrity, a composite unique constraint has been applied to the combination
 of the employee_id and year columns in the prod_hr_fact. This architectural rule ensures that each employee can 
have exactly one record per calendar year, completely eliminating the risk of duplicate entries
 or overlapping snapshots during annual reporting.

```sql
CREATE TABLE IF NOT EXISTS fact_HR_records (
record_id                                 VARCHAR(50),
employee_id                               VARCHAR(50),
department_id                             VARCHAR(50),
year                                      VARCHAR(10),
annual_salary                             VARCHAR(50),
bonus_amount                              VARCHAR(50),
performance_rating                        VARCHAR(50),
satisfaction_score                        VARCHAR(50),
overtime_hours                            VARCHAR(50),
abscences_days                            VARCHAR(50),
training_hours                            VARCHAR(50),
promotion_flag                            VARCHAR(50),
attrition_flag                            VARCHAR(50),
work_mode                                 VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS employee (
employee_id                               VARCHAR(50),
first_name                                VARCHAR(50),
last_name                                 VARCHAR(50),
gender                                    VARCHAR(50),
date_of_birth                             VARCHAR(50),
hire_date                                 VARCHAR(50),
termination_date                          VARCHAR(50),
marital_status                            VARCHAR(50),
education_level                           VARCHAR(50),
job_level                                 VARCHAR(50),
job_title                                 VARCHAR(50),
department_id                             VARCHAR(50),
employee_status                           VARCHAR(50),
email                                     VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS department (
department_id                             VARCHAR(50),
department_name                           VARCHAR(50),
division                                  VARCHAR(50),
location                                  VARCHAR(50),
budget                                    VARCHAR(50),
manager_name                              VARCHAR(50),
cost_center                               VARCHAR(50)
);



CREATE TABLE IF NOT EXISTS prod_hr_department(
department_id                             INT                                  PRIMARY KEY,
department_name                           VARCHAR(50),
division                                  VARCHAR(50),
location                                  VARCHAR(50),
budget                                    NUMERIC(12,2),
manager_name                              VARCHAR(50),
cost_center                               VARCHAR(10)
);



CREATE TABLE IF NOT EXISTS prod_hr_employee (
employee_id                               INT                                  PRIMARY KEY,
first_name                                VARCHAR(50),
last_name                                 VARCHAR(50), 
gender                                    VARCHAR(50),
date_of_birth                             DATE, 
hire_date                                 DATE,
termination_date                          DATE,
marital_status                            VARCHAR(50),
education_level                           VARCHAR(50),
job_level                                 VARCHAR(50),
job_title                                 VARCHAR(50),
department_id                             INT,
employee_status                           VARCHAR(50),
employee_email                            VARCHAR(50),

CONSTRAINT fk_employee_department
 FOREIGN KEY (department_id)
 REFERENCES prod_hr_department(department_id)
 );


CREATE TABLE IF NOT EXISTS prod_hr_fact(
record_id                                 INT                                  PRIMARY KEY,
employee_id                               INT,
department_id                             INT,
year                                      INT,
annual_salary                             NUMERIC(12,2),
bonus_amount                              NUMERIC(12,2),
performance_rating                        NUMERIC(3,2),
satisfaction_score                        NUMERIC(3,2),
overtime_hours                            NUMERIC(3,2),
abscences_days                            INT,
training_hours                            INT,
promotion_flag                            VARCHAR(3),
attrition_flag                            VARCHAR(3),
work_mode                                 VARCHAR(10),

CONSTRAINT fk_fact_department
FOREIGN KEY (department_id)
REFERENCES prod_hr_department(department_id),

CONSTRAINT fk_fact_employee
FOREIGN KEY (employee_id)
REFERENCES prod_hr_employee(employee_id)
);


ALTER TABLE prod_hr_fact
ADD CONSTRAINT uq_fact_employee_year
UNIQUE (employee_id,year)

ALTER TABLE prod_hr_fact
ALTER COLUMN performance_rating TYPE NUMERIC(8,2),
ALTER COLUMN satisfaction_score TYPE NUMERIC(8,2),
ALTER COLUMN overtime_hours     TYPE NUMERIC(8,2);


ALTER TABLE prod_hr_employee
ADD employment_status_quality       VARCHAR(20),
ADD age_quality_flag                VARCHAR(20),
ADD hire_date_quality_flag          VARCHAR(20);

ALTER TABLE prod_hr_employee
ALTER COLUMN employment_status_quality TYPE VARCHAR(100),
ALTER COLUMN age_quality_flag TYPE          VARCHAR(100),
ALTER COLUMN hire_date_quality_flag TYPE    VARCHAR(100);





ALTER TABLE prod_hr_fact
ADD attrition_quality               VARCHAR(100)
```






















