create or replace database visitdb;
use visitdb;
select current_database();

create or replace schema Bronze_sch;
create or replace schema Silver_sch;
create or replace schema Gold_sch;



-- Bronze Schema Work
use schema Bronze_sch;

use role accountadmin;

create or replace storage integration s3_integration
type = external_stage
storage_provider='S3'
enabled=true
storage_aws_role_arn = "arn:aws:iam::783241340467:role/team_json_role_one"
storage_allowed_locations = ('s3://meditek-snowflake-project/json/')
comment = 'secure_s3_storage_integration';

desc integration s3_integration;
