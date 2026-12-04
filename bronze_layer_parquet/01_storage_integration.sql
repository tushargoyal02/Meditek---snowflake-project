-- create or replace database parquet;
use parquet;
-- create or replace schema parquetB;
use schema parquetB;
use role accountadmin;
-- creating storage INTEGRATION 
create storage integration s3_parquets
  type = external_stage
  storage_provider = 'S3'
  enabled = true
  storage_aws_role_arn = 'arn:aws:iam::783241340467:role/team_parquet_role'
  storage_allowed_locations = ('s3://meditek-snowflake-project/parquet');
