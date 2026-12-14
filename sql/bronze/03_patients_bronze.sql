
-- CREATE BRONZE TABLE AND LOAD PATIENTS CSV FILES

create table if not exists meditekdb.bronze_sch.patients_raw (
    patient_id varchar,
    first_name varchar,
    last_name varchar,
    dob varchar,
    gender varchar,
    phone varchar,
    email varchar,
    national_id varchar,
    city varchar,
    insurance_plan varchar,
    updated_at varchar,
    src_file varchar,
    src_row number,
    loaded_at timestamp_ntz default current_timestamp()
);

-- LOAD PATIENTS CSV FILES

copy into meditekdb.bronze_sch.patients_raw
(
    patient_id,
    first_name,
    last_name,
    dob,
    gender,
    phone,
    email,
    national_id,
    city,
    insurance_plan,
    updated_at,
    src_file,
    src_row,
    loaded_at
)
from (
    select
        $1, $2, $3, $4, $5, $6, $7,
        $8, $9, $10, $11,
        metadata$filename,
        metadata$file_row_number,
        current_timestamp()::timestamp_ntz
   -- USE THE CORRECT PROJECT STAGE
from @meditekdb.bronze_sch.meditek_stage/
)
file_format = (
    format_name = 'meditekdb.bronze_sch.meditek_csv_format'
)
pattern = '.*patients_.*[.]csv'
on_error = 'abort_statement';
