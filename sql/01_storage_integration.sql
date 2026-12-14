-- CREATE SEPARATE CSV STORAGE INTEGRATION

create storage integration if not exists csv_s3_integration
    type = external_stage
    storage_provider = 'S3'
    enabled = true
    storage_aws_role_arn = 'arn:aws:iam::515794173360:role/Meditek_S3_Role'
    storage_allowed_locations = ('s3://meditek-snowflake-project/csv/');