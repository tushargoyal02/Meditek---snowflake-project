CREATE OR REPLACE STAGE Meditek_stage
URL = 's3://meditek-snowflake-project/json/'
storage_integration=S3_integration;
DESC STAGE bronze_sch.Meditek_stage;
 
list @Meditek_stage;