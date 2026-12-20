/*
=========================================================
PURPOSE:
This script defines the production tables used to store
the cleaned and transformed HR datasets.

The production database is structured into three main tables:

1. prod_hr_department
2. prod_hr_employee
3. prod_hr_fact

The tables are designed to support data integrity,
structured workforce reporting, and SQL-based business analysis.

=========================================================
*/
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
