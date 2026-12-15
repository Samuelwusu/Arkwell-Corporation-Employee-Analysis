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

## 4. ETL Architecture and Workflow

The project implements an automated Extract, Transform, and Load (ETL) architecture using PostgreSQL stored procedures.

The ETL process transforms the initially imported HR datasets into structured production tables through a series of automated data preparation and loading operations.

### 4.1 Overall Data Processing Workflow

The project follows this workflow:

**Raw Data Import → Staging Tables → Automated ETL Pipeline → Production Tables → Business Analysis and Insights**

### 4.2 Explanation of the Workflow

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

### 4.3 Staging Table Management

Following successful processing and loading, each ETL procedure truncates its corresponding staging table.

This prepares the staging environment for subsequent data imports while retaining the processed records in the production tables.


