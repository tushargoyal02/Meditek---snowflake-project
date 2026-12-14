
-- doctors bronze

create table if not exists meditekdb.bronze_sch.doctors_raw (
    doctor_id varchar,
    doctor_name varchar,
    dept_id varchar,
    speciality varchar,
    experience_years varchar,
    src_file varchar,
    loaded_at timestamp_ntz default current_timestamp()
);

-- load doctors csv

copy into meditekdb.bronze_sch.doctors_raw
(
    doctor_id,
    doctor_name,
    dept_id,
    speciality,
    experience_years,
    src_file,
    loaded_at
)
from (
    select
        $1,
        $2,
        $3,
        $4,
        $5,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    -- USE THE ACTUAL PROJECT STAGE
from @meditekdb.bronze_sch.s3_integration/doctors.csv
)
file_format = (
    format_name = 'meditekdb.bronze_sch.meditek_csv_format'
)
on_error = 'abort_statement';