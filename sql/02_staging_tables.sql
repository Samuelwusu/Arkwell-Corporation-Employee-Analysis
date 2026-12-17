/*
=========================================================
FILE: 02_staging_tables.sql

PURPOSE:
This script documents the creation of the raw/staging tables
used to store the original HR datasets imported into PostgreSQL.

The staging tables serve as the source tables for the automated
ETL procedures.

TABLES:
1. employee
2. department
3. fact_hr_records

NOTE:
The staging tables preserve the source data structure before
transformation and loading into the production database.
=========================================================
*/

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
