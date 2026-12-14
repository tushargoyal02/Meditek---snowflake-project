create or replace stage Bronze_sch.Meditek_stage
url = 's3://meditek-snowflake-project/json/'
storage_integration = s3_integration;

desc stage Bronze_sch.Meditek_stage;
list @Bronze_sch.Meditek_stage;
