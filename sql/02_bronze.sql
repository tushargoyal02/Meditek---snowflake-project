
-- departments bronze table

create table meditek_db.bronze_schema.departments_raw (
    dept_id varchar(50),
    dept_name varchar,
    location varchar,
    src_file varchar,
    loaded_at timestamp_ntz
);

-- load departments data from s3 stage

copy into meditek_db.bronze_schema.departments_raw
(
    dept_id,
    dept_name,
    location,
    src_file,
    loaded_at
)
from (
    select
        $1,
        $2,
        $3,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @meditek_db.csv_schema.meditek_csv_stage/departments.csv
)
file_format = (
    format_name = 'meditek_db.csv_schema.meditek_csv_format'
)
on_error = 'continue';



-- doctors bronze table

create table meditek_db.bronze_schema.doctors_raw (
    doctor_id varchar,
    doctor_name varchar,
    dept_id varchar,
    speciality varchar,
    experience_years varchar,
    src_file varchar,
    loaded_at timestamp_ntz
);


-- load doctors data from s3 stage

copy into meditek_db.bronze_schema.doctors_raw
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
    from @meditek_db.csv_schema.meditek_csv_stage/doctors.csv
)
file_format = (
    format_name = 'meditek_db.csv_schema.meditek_csv_format'
)
on_error = 'continue';


-- patients bronze table

create table meditek_db.bronze_schema.patients_raw (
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
    loaded_at timestamp_ntz
);

-- load patients data from s3 stage

copy into meditek_db.bronze_schema.patients_raw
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
        $1,
        $2,
        $3,
        $4,
        $5,
        $6,
        $7,
        $8,
        $9,
        $10,
        $11,
        metadata$filename,
        metadata$file_row_number,
        current_timestamp()::timestamp_ntz
    from @meditek_db.csv_schema.meditek_csv_stage/patients_2026-11-01.csv
)
file_format = (
    format_name = 'meditek_db.csv_schema.meditek_csv_format'
)
on_error = 'continue';
