 CREATE DATABASE IF NOT EXISTS Meditekdb;
use Meditekdb;

CREATE SCHEMA IF NOT EXISTS Bronze_sch;
CREATE SCHEMA IF NOT EXISTS Silver_sch;
CREATE SCHEMA IF NOT EXISTS Gold_sch;
USE DATABASE Meditekdb;

 
 
-- BRONZE SCHEMA WORK
use schema Meditekdb.Bronze_sch;

use role accountadmin;
 USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE STORAGE INTEGRATION s3_integration
TYPE = EXTERNAL_STAGE
STORAGE_PROVIDER = S3
ENABLED = TRUE
STORAGE_AWS_ROLE_ARN =
'arn:aws:iam::783241340467:role/team_json_role_two'
STORAGE_ALLOWED_LOCATIONS =
('s3://meditek-snowflake-project/json/');

DESC INTEGRATION s3_integration;
