# CDEBite Unified Data Platform

**A Production-Grade Multi-Source Data Engineering Platform for On-Demand Food Delivery Analytics**

---

## 1. Project Overview

### 1.1 Background

CDEBite is an on-demand food delivery platform headquartered in Lisbon, Portugal, connecting customers with local restaurants and delivery couriers across Lisbon, Porto, Braga, and Coimbra.

As the business continues to scale, its operational data is distributed across multiple disconnected systems. Transactional records are maintained in Supabase PostgreSQL, application clickstream and courier telemetry data are stored as partitioned Parquet files in AWS S3, while commercial and operational information is maintained across four manually updated Google Sheets.

The absence of a unified data architecture has created significant challenges around data accessibility, consistency, reconciliation, and business intelligence.

Consequently, leadership faces several critical blind spots:

- **Unclear Order Profitability:** Difficulty calculating accurate net contribution margins due to fragmented payment attempts, promotional discounts, restaurant commissions, courier compensation, and customer refunds.
- **Unexplained Delivery Delays:** Limited visibility into restaurant preparation times, courier transit times, shift coverage, and delivery performance across different cities.
- **Unverified Marketing Performance:** Inability to reliably measure promotional effectiveness, customer retention, and conversion across the application ordering funnel.
- **Data Reliability Challenges:** Reporting inconsistencies caused by duplicate transactions, inconsistent spreadsheet formats, late-arriving telemetry events, and changing commercial agreements.

To address these challenges, this project implements a centralized data engineering solution designed to integrate different data sources, establish reliable data pipelines, and deliver analytics-ready dimensional data models.

### 1.2 Project Objective

The primary objective is to design and implement a production-grade data platform that consolidates CDEBite's operational data into a unified analytical environment.

The solution establishes an automated data pipeline that extracts data from multiple sources, lands raw data in a cloud-based storage, transforms and validates datasets, and loads curated dimensional models into a centralized data warehouse.

The resulting platform provides a reliable foundation for data-driven business intelligence and machine learning.

## 2. Project Architecture

 ![Architecture diagram](img.png)

## 3. Data Source 

The platform integrates eleven data entities across three distinct source environments.

| **#** | **Source** | **Location** | **Format** | **Entities** |
|---|---|---|---|---|
| 1 | Supabase PostgreSQL | Transactional DB (credentials in AWS SSM) | Database tables | users, restaurants, orders, order_items, payments, couriers |
| 2 | AWS S3 events and telemetry | Source S3 bucket, year=/month=/day= partitions | Parquet | app_events, driver_gps_pings |
| 3 | Google Sheets | 4 operational spreadsheets | Spreadsheet | Courier shifts and incentives, marketing campaigns and promos, support refunds and disputes, restaurant commission contracts |

The extraction process is designed to preserve source records while capturing relevant metadata like load time.

---

## 4. Technology Stack and Engineering Decisions

The platform combines cloud infrastructure, orchestration, transformation, containerization and automation technologies.

| Technology Concept | Tool Used | Application in the Project | Reason |
|---|---|---|---|

| Infrastructure as Code | Terraform | For Provisioning and managing AWS resources and Snowflake infrastructure. | Enables repeatable, version-controlled, and consistent infrastructure deployment. |
| Cloud Storage | AWS S3 | Stores raw source extracts and Parquet files. | It provides scalable and cost-effective object storage. |
| Orchestration | Apache Airflow | It coordinates extraction and ingestion workflows. | Supports scheduling, task dependencies, retries, and workflow monitoring. |
| Data Warehouse | Snowflake | Hosting the datasets for transformation. | its cheap, easy to use and it's analytical processing features. |
| Data Transformation | dbt | For building staging, intermediate, and dimensional data models. | For it's data tests, and maintainability. |
| CI/CD | GitHub Actions | Runs code-quality checks and builds and pushes Docker images. | Automates validation and deployment workflows. |
| Containerization | Docker | Packages Airflow DAGs, Python code, and required dependencies. | Provides a consistent and reproducible execution environment. |

---

## 5. Project Structure

The following illustrates the repository organization. 

text
unified-data-platform/
│
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── cd.yml
├── airflow/
│   ├── dags/
│   ├── include/
│   └── sql/
│
├── dbt/
│   └── cdebite/                        
│       ├── macros/
│       │   └── generate_schema_name.sql
│       ├── models/
│       │   ├── staging/
│       │   │   ├── event_streams/          
│       │   │   ├── postgres/               
│       │   │   └── spreadsheets/ 
│       │   │                        
│       │   ├── intermediate/             
│       │   │   ├── profitability/
│       │   │   ├── delivery_performance/
│       │   │   └── marketing/
│       │   │                                  
│       │   │                               
│       │   └── marts/
│       │       
│       ├── analyses/
│       ├── seeds/
│       ├── snapshots/
│       ├── tests/
│       ├── dbt_project.yml
│       ├── packages.yml
│       ├── package-lock.yml
│       └── README.md    
│
├── terraform/
│   ├── snowflake_objects.tf
│   ├── backend.tf
│   ├── datalake.tf
│   ├── variables.tf
│   └── providers.tf
│
│
├── Ingestion/
│
├── Dockerfile
├── requirements.txt
├── .gitignore
└── README.md
---

## 6. Project Workflow

This project was developed in several stages, starting with data extraction and landing, followed by cloud infrastructure provisioning, Snowflake ingestion, data transformation, and workflow orchestration.

### Step 1: Data Extraction and Landing (Python)

The first stage involved developing a Python script that defines three reusable Python functions to handle the extraction of the data from the three source environments converted into Parquet files and stored in AWS S3 data lake using a consistent folder structure.

All three sources land in the same bucket, s3://cdebite-data-lake/, under a consistent pattern:

```
raw_data/{source}/{table_name}.parquet
```

During extraction I introduced a metadata column (load_time) for each extracted table.

- `load_time`: Timestamp indicating when the data was extracted and loaded into the data lake.
---

### Step 2: Cloud Infrastructure Provisioning (Terraform)

Terraform was used to manage the infrastructure and establish the resources required for the data platform.

The main resources provisioned included:

- **AWS S3:** Created the data lake bucket for storing extracted datasets.
- **Terraform remote state:** Configured an S3 bucket location to store Terraform state remotely, allowing infrastructure changes to be tracked and managed consistently.
- **Snowflake:** Used the Terraform Snowflake provider to provision the required databases and schemas.

### Step 3: Snowflake Table and File Format Configuration

After provisioning the Snowflake database and schemas, I configured the destination tables and file formats required for data ingestion.

The tables were created to represent the datasets extracted from the source systems, providing structured destinations for the Parquet files stored in S3.

I created the Snowflake tables, external stage and file formats through **Snowsight** rather than Terraform because of stability and provider support limitations by Terraform.

The file formats were configured to recognise the Parquet files in the S3 data lake, allowing Snowflake to interpret the incoming data during loading.

### Step 4: Data Ingestion into Snowflake (COPY INTO)

With the S3 landing layer and Snowflake destination tables in place, I developed SQL ingestion scripts using Snowflake's `COPY INTO` command.

```
COPY INTO USERS
FROM @s3_stage/postgres/users.parquet
FILE_FORMAT = (FORMAT_NAME = 'S3_PARQUET_FORMAT')
MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE;
```

These statements load the extracted Parquet files from the corresponding S3 locations into their respective Snowflake tables.

| Source | S3 Location | Snowflake Destination |
|---|---|---|
| PostgreSQL | `raw_data/postgres/{table}/` | `BRONZE_SCHEMA.{TABLE}` |
| S3 events and telemetry | `raw_data/events_streams/{entity}/` | `BRONZE_SCHEMA.{ENTITY}` |
| Google Sheets | `raw_data/google_sheets/{sheet}/` | `BRONZE_SCHEMA.{SHEET}` |

This established Snowflake as the central warehouse where data from the different source environments could be consolidated before transformation.

### Step 5: Data Transformation and Modeling (dbt)

After successfully loading the source datasets into Snowflake, I initialised a dbt project to manage the transformation and modelling layer.

I configured the `profiles.yml` file to establish a connection between dbt and Snowflake, specifying the required connection details, database, schema, and execution settings.

With the connection established, I started developing dbt models to organise and transform the ingested data into analytical datasets.

The transformation layer follows a layered modelling approach:

- **staging:** Here the source data are standardized, including column names, data types, and basic cleaning.
- **intermediate:** Combines and enriches datasets to implement business logic and prepare data for dimensional modelling.
- **marts:** This model creates the final facts and dimention tables to support business reporting requirements

The objective of this layer is to transform the raw operational data into reliable and business-oriented datasets that can support analysis of order profitability, delivery performance, and marketing operations.

### Step 6: Workflow Orchestration (Apache Airflow)

After developing the individual Python extraction functions and Snowflake ingestion SQL scripts, I moved towards orchestrating the pipeline using Apache Airflow.

The intention was to bring the separate pipeline components together into a coordinated workflow, managing the movement of data from the source systems into AWS S3 and subsequently into Snowflake.

I extended the existing Python extraction functions into Airflow tasks using `PythonOperator`. These tasks were responsible for extracting data from the source systems and landing the resulting Parquet files in S3.

For the Snowflake ingestion stage, I incorporated the previously developed `COPY INTO` SQL statements using `SQLExecuteQueryOperator`.

This orchestration layer is intended to manage task dependencies, execution order, retries, and pipeline monitoring.

### Step 7: CI/CD Integration (GitHub Actions)

To introduce automation into the development workflow, I configured GitHub Actions for continuous integration and continuous delivery.

The CI/CD workflows are designed to automate code validation and support consistent deployment practices.

The main activities include:

- Running Python code-quality checks using Ruff.
- Building Docker images containing the application and pipeline dependencies.
- Supporting the publishing of Docker images to the configured container registry.

---

## 7. Challenges and Limitations

Although the core pipeline components have been developed, a few challenges remain:

- **Airflow DAG Discovery:** The Airflow UI is not consistently detecting the DAG, preventing reliable orchestration. For now, I use the standalone Python pipeline to execute the extraction and ingestion processes while investigating the issue.

- **Terraform Snowflake Support:** Terraform was used to provision Snowflake databases and schemas. However, due to provider stability limitations when creating tables and file formats, these resources were created manually through Snowsight.

---

### Current Implementation Status

| Component | Status |
|---|---|
| Data Ingestion | Implemented |
| Cloud Provisioning with Terraform | Implemented |
| dbt Transformations | Implemented |
| Airflow DAG orchestration | Under investigation |
| GitHub Actions CI/CD | Configured, but workflow errors remain |

---

## 9. Future Enhancements

The project currently has a working foundation for extracting and consolidating multi-source data, loading it into Snowflake, and developing analytical models with dbt. The remaining focus is improving orchestration reliability and completing the integration of the individual pipeline components.

---