
-- meditek project
-- storage integration configuration

create storage integration s3_integration
    type = external_stage
    storage_provider = s3
    enabled = true
    storage_aws_role_arn = 'arn:aws:iam::783241340467:role/team_csv_second_role'
    storage_allowed_locations = ('s3://meditek-snowflake-project/csv/');
