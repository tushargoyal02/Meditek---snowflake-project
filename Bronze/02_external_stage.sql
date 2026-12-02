create or replace stage Bronze_sch.visit_stage
url = 's3://meditek-snowflake-project/json/'
storage_integration = s3_integration;

desc stage Bronze_sch.visit_stage;
list @Bronze_sch.visit_stage;
