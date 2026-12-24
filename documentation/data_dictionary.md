# HR Database Data Dictionary

## 1. Dataset Overview

This project uses three primary datasets: Employee, Department, and HR Fact Records.

Together, these datasets provide information about the organisation's workforce, departmental structure, and annual employee-related records.

The datasets were initially imported into PostgreSQL as raw tables and subsequently processed through SQL-based data cleaning, validation, and ETL automation procedures before being loaded into production tables.

### 1.1 Employee Dataset

The Employee dataset contains employee-level information about individuals within the organisation.

It provides information used to understand employee demographics, employment status, hiring information, and termination details.

This dataset serves as the central employee reference for the HR database.

### 1.2 Department Dataset

The Department dataset contains information about the organisation's departments.

It provides details about departmental identification, department names, management, locations, and budget information.

This dataset helps connect employees and workforce records to their respective organisational departments.

### 1.3 HR Fact Records Dataset

The HR Fact Records dataset contains annual employee-related information.

It includes workforce indicators such as salary, bonus, performance rating, satisfaction score, overtime hours, training hours, promotion, and attrition information.

Unlike the Employee dataset, which contains employee-level information, the HR Fact Records dataset contains records associated with employees across different reporting years.

It provides the foundation for analysing workforce trends and identifying patterns over time.

### 1.4 Dataset Purpose

The three datasets were combined to establish a structured HR database capable of supporting:

- Employee and workforce reporting.
- Departmental analysis.
- Salary and compensation analysis.
- Employee performance analysis.
- Employee satisfaction analysis.
- Training and promotion analysis.
- Employee attrition Analysis.
- Historical workforce trend analysis.

## 2. Dataset Scope

The project covers three main areas of HR information:

| Dataset         | Description                                       | Record Level        |
| --------------- | ------------------------------------------------- | ------------------- |
| Employee        | Employee demographics and employment information  | Employee level      |
| Department      | Departmental structure and management information | Department level    |
| HR Fact Records | Annual employee-related workforce information     | Employee-year level |

### 2.1 Dataset Coverage

This project uses three original HR datasets, which were imported into PostgreSQL as raw tables before undergoing data profiling, cleaning, transformation, and ETL processing.

To distinguish the original datasets from the transformed production tables, dataset coverage is documented at two levels.

#### A. Raw Dataset Coverage

This section describes the datasets as initially imported into PostgreSQL, before the project's data cleaning and transformation processes.

| Raw Dataset | Number of Records | Number of Columns | Reporting Period |
|---|---:|---:|---|
| Employee | 11,000 | 14 | Not applicable |
| Department | 11 | 7 | Not applicable |
| HR Fact Records | 36,865 | 14 | 2022 - 2025 |

#### B. Production Dataset Coverage

This section describes the final production tables after data cleaning, validation, transformation, and ETL processing.

The production dataset statistics may differ from the original datasets due to the removal of duplicate records, transformation of existing columns, and introduction of additional data quality indicators.

| Production Table | Number of Records | Number of Columns | Reporting Period |
|---|---:|---:|---|
| `prod_hr_employee` | 11,000 |17| Not applicable |
| `prod_hr_department` | 10 | 7 | Not applicable |
| `prod_hr_fact` | 36,140 | 15 | 2022 - 2025 |



### 2.2 Unit of Analysis

The unit of analysis differs across the datasets:

- Employee: One record represents an employee.
- Department: One record represents a department.
- HR Fact Records: One record represents an employee's HR information for a particular year.

The intended grain of the production HR fact table is one record per employee per year, enforced through a unique constraint on `employee_id` and `year`.

## 3. Database Table Overview

The PostgreSQL database is organised into two main layers: raw/staging tables and production tables.

### 3.1 Raw/Staging Tables

The raw tables contain the initially imported datasets. They serve as the starting point for data profiling, cleaning, validation, and transformation.

| Table Name | Description |
|---|---|
| `employee` | Stores the initially imported employee dataset. |
| `department` | Stores the initially imported department dataset. |
| `fact_hr_records` | Stores the initially imported annual HR fact records. |

### 3.2 Production Tables

The production tables contain the transformed data prepared for reliable querying and analysis.

| Table Name | Description |
|---|---|
| `prod_hr_employee` | Stores cleaned and validated employee-level information. |
| `prod_hr_department` | Stores structured departmental information. |
| `prod_hr_fact` | Stores transformed annual employee HR records. |

### 3.3 ETL Architecture and Workflow

The project implements an automated Extract, Transform, and Load (ETL) architecture using PostgreSQL stored procedures.

The ETL process transforms the initially imported HR datasets into structured production tables through a series of automated data preparation and loading operations.

### 3.3a Overall Data Processing Workflow

The project follows this workflow:

**Raw Data Import → Staging Tables → Automated ETL Pipeline → Production Tables → Business Analysis and Insights**

### 3.3b Explanation of the Workflow

**Stage 1: Raw Data Import**

The original Employee, Department, and HR Fact Records datasets are imported into PostgreSQL for processing.

**Stage 2: Staging Tables**

The imported datasets are stored in their respective staging tables:

- `employee`
- `department`
- `fact_hr_records`

These tables serve as the source of data for the ETL procedures.

**Stage 3: Automated ETL Pipeline**

PostgreSQL stored procedures perform the data preparation and loading operations.

The procedures incorporate several operations, including:

- Data cleaning and standardisation.
- Data type transformations.
- Identification and handling of duplicate or invalid records.
- Data quality validation.
- Loading transformed records into production tables.
- Updating existing records through upsert operations where applicable.

The project uses three main ETL procedures:

- `automate_department_pipeline()`
- `automate_employee_pipeline()`
- `automate_hr_fact_records()`

An integrated procedure, `run_entire_star_schema_pipeline()`, coordinates the execution of the individual procedures.

**Stage 4: Production Tables**

After successful processing, transformed records are loaded into the production tables:

- `prod_hr_department`
- `prod_hr_employee`
- `prod_hr_fact`

These tables provide the structured data foundation for subsequent querying and workforce analysis.

**Stage 5: Business Analysis and Insights**

SQL queries are applied to the production tables to investigate workforce trends, identify patterns, and uncover potential HR challenges.

The analysis aims to translate structured HR data into meaningful business insights that can support evidence-based decision-making.

### 3.3c Staging Table Management

As part of the ETL automation process, the project implements staging table cleanup after successful data processing and loading.

Once the transformed records have been successfully loaded into their respective production tables, the staging tables are truncated to remove the previously processed records.

This approach is implemented across all three ETL procedures:

| ETL Procedure | Staging Table | Production Table | Post-Load Action |
|---|---|---|---|
| `automate_department_pipeline()` | `department` | `prod_hr_department` | Truncate staging table after successful loading. |
| `automate_employee_pipeline()` | `employee` | `prod_hr_employee` | Truncate staging table after successful loading. |
| `automate_hr_fact_records()` | `fact_hr_records` | `prod_hr_fact` | Truncate staging table after successful loading. |

**Purpose of Staging Table Cleanup**

- Prevents previously processed records from remaining in the staging tables.
- Keeps the staging environment ready for subsequent data imports.
- Supports a repeatable ETL workflow.
- Helps separate newly imported raw records from previously processed production records.

**Important:** Staging table truncation is performed only after successful processing and loading. If the ETL process fails before completion, the intention is to preserve the staging data for investigation and recovery.

The production tables retain the processed records and serve as the primary data source for subsequent workforce analysis and reporting.

## 4. Employee Table Data Dictionary

### 4.1 Production Table: `prod_hr_employee`

**Description:** Contains structured employee-level information, including employment details and data quality indicators.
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

### Note:
Ambiguous Date Resolution (Dominant-Format Inference): Raw date entries contained mixed formatting, creating ambiguity for dates where both day and month values were ≤ 12 (e.g., 03.04.2026). Based on dataset profiling, dd.mm.yyyy was identified as the dominant format and applied as the standard parsing rule across all ambiguous records to ensure temporal consistency without dropping rows.

 ## 5. Department Table Data Dictionary

5.1 Production Table: prod_hr_department

Description: Contains structured departmental information used to organise and analyse workforce data by department.
| Column Name              | Data Type    | Key/ Constraint |  Description                                         |
|--------------------------|--------------|-----------------|------------------------------------------------------|
| department_id            | INT          | Primary Key     |  Unique identifier for each department               |
| department_name          | VARCHAR(50)  | None            |  Name of department                                  |
| division                 | VARCHAR(50)  | None            |  Categorizes the department by its business function |
| location                 | VARCHAR(50)  | None            |  location of the department across Europe            |
| budget                   | NUMERIC(12,2)| None            |  budget for each department                          |
| manager_name             | VARCHAR(50)  | None            |  Contains Manager for each department                |
| Cost_center              | VARCHAR(50)  | None            |  Internal cost-center code                           |


## 6. HR Fact Table Data Dictionary

### 6.1 Production Table: prod_hr_fact

Description: Contains annual employee-related information used for workforce analysis and reporting.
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

#### * Note: To guarantee data integrity, a composite unique constraint has been applied to the combination
 of the employee_id and year columns in the prod_hr_fact. This architectural rule ensures that each employee can 
have exactly one record per calendar year, completely eliminating the risk of duplicate entries
 or overlapping snapshots during annual reporting.

## 7. Database Relationships

The production database uses a relational structure to connect employee information, departmental information, and annual HR records.

### 7.1 Employee and Department Relationship

The employee table contains employee-level information, while the department table contains departmental information.

The department identifier is used to associate employees with their respective departments.

### 7.2 Employee and HR Fact Relationship

The employee table is connected to the HR fact table through `employee_id`.

An employee can have multiple records in the HR fact table because the fact table stores annual information.

### 7.3 Relationship Summary

<img width="591" height="426" alt="diagram" src="https://github.com/user-attachments/assets/93228692-c325-4120-82ee-e885e65c92d7" />


### 7.4 Fact Table Grain

The intended grain of `prod_hr_fact` is one record per employee per reporting year.

The following unique constraint enforces this rule:

`UNIQUE (employee_id, year)`

This prevents multiple production fact records from being stored for the same employee and reporting year.
