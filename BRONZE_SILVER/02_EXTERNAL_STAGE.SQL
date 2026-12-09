CREATE OR REPLACE STAGE visit_stage
URL = 's3://meditek-snowflake-project/json/'
storage_integration=S3_integration;
DESC STAGE VISITDB.BRONZE.VISIT_STAGE;
desc stage visit_stage;
list @visit_stage;
