
# Meditek - Snowflake Data Engineering Project

## Project Overview
This project implements a CSV-based data pipeline using AWS S3 and Snowflake.

## Architecture
- Bronze Layer: Raw CSV data
- Silver Layer: Cleaned and transformed data
- Gold Layer: Analytical dimension tables

## Technologies Used
- Snowflake
- AWS S3
- AWS SNS
- Snowpipe
- SQL
- Python (Boto3)

## Source Data
- Departments
- Doctors
- Patients

## Implemented Features
- AWS S3 integration
- CSV file loading
- Bronze, Silver and Gold layers
- Data cleaning and transformation
- SCD Type 2 for patient history
- Snowflake Streams
- Stored Procedures
- Snowpipe auto-ingestion
- Scheduled Tasks
- Gold layer analytics

## Gold Layer Analytics
- Doctors by department
- Average doctor experience
- Patients by city
- Patients by insurance plan
- Patient data quality analysis

## Project Database
Database: MEDITEKDB

Schemas:
- BRONZE_SCH
- SILVER_SCH
- GOLD_SCH

## Future Improvements
- Power BI dashboard
- Additional data quality checks
- Pipeline monitoring
- Project testing and documentation
