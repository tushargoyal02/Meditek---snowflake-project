
-- CREATE CSV SNOWPIPES FOR AUTO INGESTION

-- 1. DEPARTMENTS PIPE

create pipe if not exists meditekdb.bronze_sch.departments_csv_pipe
    auto_ingest = true
    integration = 'CSV_SNS_INT'
as
copy into meditekdb.bronze_sch.departments_raw
(
    dept_id, dept_name, location, src_file, loaded_at
)
from (
    select
        $1, $2, $3,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @meditekdb.bronze_sch.csv_meditek_stage
)
file_format = (
    format_name = 'meditekdb.bronze_sch.meditek_csv_format'
);


-- 2. DOCTORS PIPE

create pipe if not exists meditekdb.bronze_sch.doctors_csv_pipe
    auto_ingest = true
    integration = 'CSV_SNS_INT'
as
copy into meditekdb.bronze_sch.doctors_raw
(
    doctor_id, doctor_name, dept_id, speciality,
    experience_years, src_file, loaded_at
)
from (
    select
        $1, $2, $3, $4, $5,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @meditekdb.bronze_sch.csv_meditek_stage
)
file_format = (
    format_name = 'meditekdb.bronze_sch.meditek_csv_format'
);


-- 3. PATIENTS PIPE

create pipe if not exists meditekdb.bronze_sch.patients_csv_pipe
    auto_ingest = true
    integration = 'CSV_SNS_INT'
as
copy into meditekdb.bronze_sch.patients_raw
(
    patient_id, first_name, last_name, dob, gender,
    phone, email, national_id, city, insurance_plan,
    updated_at, src_file, src_row, loaded_at
)
from (
    select
        $1, $2, $3, $4, $5, $6, $7,
        $8, $9, $10, $11,
        metadata$filename,
        metadata$file_row_number,
        current_timestamp()::timestamp_ntz
    from @meditekdb.bronze_sch.csv_meditek_stage
)
file_format = (
    format_name = 'meditekdb.bronze_sch.meditek_csv_format'
);
