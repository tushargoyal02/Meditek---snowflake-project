use role accountadmin;

create database if not exists Meditekdb;
use database Meditekdb;

create schema if not exists Bronze_sch;
use schema Bronze_sch;

-- creating storage INTEGRATION 
create storage integration if not exists s3_integration
  type = external_stage
  storage_provider = 'S3'
  enabled = true
  storage_aws_role_arn = 'arn:aws:iam::783241340467:role/team_parquet_role'
  storage_allowed_locations = ('s3://meditek-snowflake-project/parquet');
