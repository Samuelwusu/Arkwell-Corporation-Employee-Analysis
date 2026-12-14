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

.
