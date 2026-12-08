select
    current_account(),
    current_role(),
    current_warehouse(),
    current_database(),
    current_schema();
    show databases like 'MEDITEK_DB';
    show schemas in database meditek_db;
    show tables in schema meditek_db.csv_schema;
    show stages in schema meditek_db.csv_schema;
    list @meditek_db.csv_schema.meditek_csv_stage;
    show file formats in schema meditek_db.csv_schema;
    describe file format meditek_db.csv_schema.meditek_csv_format;

    select $1,$2,$3
    from @meditek_db.csv_schema.meditek_csv_stage/departments.csv
    (file_format=> 'meditek_db.csv_schema.meditek_csv_format');
    list @meditek_db.csv_schema.meditek_csv_stage;
    select metadata$filename,$1,$2,$3
from @meditek_db.csv_schema.meditek_csv_stage/departments.csv
(file_format => 'MEDITEK_DB.CSV_SCHEMA.MEDITEK_CSV_FORMAT');

--                                 PRACTISE START
use meditek_db;
create schema practise_schema;
use schema practise_schema;


create or replace table departments_raw(
dept_id varchar,
dept_name varchar,
location varchar,
src_file varchar,
loaded_at timestamp_ntz
);
show tables like '%DEPARTMENTS%' in schema meditek_db.practise_schema;
drop table bronze_departments;
desc table meditek_db.practise_schema.departments_raw;
-- glti hogyi apn ko dept_id ka datatype string rkhna tha pr apno ne use int rkha ab alter se use shi krenge
alter table departments_raw alter column dept_id set data type varchar(50);

copy into meditek_db.practise_schema.departments_raw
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

create table doctors_raw(
doctor_id varchar,
doctor_name varchar,
dept_id varchar,
speciality varchar, 
experience_years varchar,
src_file varchar,
loaded_at timestamp_ntz
);

copy into doctors_raw(
doctor_id,doctor_name,dept_id,speciality, experience_years,src_file,loaded_at
)
from (
select $1,$2,$3,$4,$5, metadata$filename,current_timestamp()::timestamp_ntz
from @meditek_db.csv_schema.meditek_csv_stage/doctors.csv  
)
file_format = (
format_name= 'meditek_db.csv_schema.meditek_csv_format'
)
on_error = 'continue';

create table patients_raw (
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
copy into meditek_db.practise_schema.patients_raw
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

create pipe meditek_db.practise_schema.patients_pipe
as
copy into meditek_db.practise_schema.patients_raw
from @meditek_db.csv_schema.meditek_csv_stage
file_format = (
    format_name = 'meditek_db.csv_schema.meditek_csv_format'
)
on_error = 'continue';
select system$pipe_status(
    'MEDITEK_DB.PRACTISE_SCHEMA.PATIENTS_PIPE'
);

create table silver_departments (
    dept_id varchar,
    dept_name varchar,
    location varchar
);
merge into meditek_db.practise_schema.silver_departments as target
using (
    select
        dept_id,
        dept_name,
        location
    from meditek_db.practise_schema.departments_raw
    qualify row_number() over (
        partition by dept_id
        order by loaded_at desc
    ) = 1
) as source
on target.dept_id = source.dept_id

when matched then update set
    target.dept_name = source.dept_name,
    target.location = source.location

when not matched then insert (
    dept_id,
    dept_name,
    location
)
values (
    source.dept_id,
    source.dept_name,
    source.location
);
-- Silver Doctors table
create table silver_doctors (
    doctor_id varchar,
    doctor_name varchar,
    dept_id varchar,
    speciality varchar,
    experience_years number
);
-- Bronze se Silver mein MERGE
merge into silver_doctors as target
using (
    select
        doctor_id,
        doctor_name,
        dept_id,
        speciality,
        try_to_number(experience_years) as experience_years
    from doctors_raw
    qualify row_number() over (
        partition by doctor_id
        order by loaded_at desc
    ) = 1
) as source
on target.doctor_id = source.doctor_id

when matched then update set
    target.doctor_name = source.doctor_name,
    target.dept_id = source.dept_id,
    target.speciality = source.speciality,
    target.experience_years = source.experience_years

when not matched then insert (
    doctor_id, doctor_name, dept_id,
    speciality, experience_years
)
values (
    source.doctor_id, source.doctor_name, source.dept_id,
    source.speciality, source.experience_years
);

-- Silver Layer – Patients
create table silver_patients (
    patient_id varchar,
    first_name varchar,
    last_name varchar,
    dob date,
    gender varchar,
    phone varchar,
    email varchar,
    national_id varchar,
    city varchar,
    insurance_plan varchar,
    updated_at timestamp_ntz
);
-- Bronze se Silver MERGE
merge into silver_patients as target
using (
    select
        patient_id,
        first_name,
        last_name,
        try_to_date(dob) as dob,
        gender,
        phone,
        email,
        national_id,
        city,
        insurance_plan,
        try_to_timestamp_ntz(updated_at) as updated_at
    from patients_raw
    qualify row_number() over (
        partition by patient_id
        order by try_to_timestamp_ntz(updated_at) desc nulls last,
                 loaded_at desc
    ) = 1
) as source
on target.patient_id = source.patient_id

when matched and source.updated_at > target.updated_at
then update set
    target.first_name = source.first_name,
    target.last_name = source.last_name,
    target.dob = source.dob,
    target.gender = source.gender,
    target.phone = source.phone,
    target.email = source.email,
    target.national_id = source.national_id,
    target.city = source.city,
    target.insurance_plan = source.insurance_plan,
    target.updated_at = source.updated_at

when not matched then insert (
    patient_id, first_name, last_name, dob, gender,
    phone, email, national_id, city, insurance_plan, updated_at
)
values (
    source.patient_id, source.first_name, source.last_name,
    source.dob, source.gender, source.phone, source.email,
    source.national_id, source.city, source.insurance_plan,
    source.updated_at
);

-- WORKING ON GOLD DIMENSION TABLE
create table dim_doctors (
    doctor_id varchar,
    doctor_name varchar,
    speciality varchar,
    experience_years number,
    dept_id varchar,
    dept_name varchar,
    location varchar
);
-- USING JOIN
insert into dim_doctors (
    doctor_id,
    doctor_name,
    speciality,
    experience_years,
    dept_id,
    dept_name,
    location
)
select
    d.doctor_id,
    d.doctor_name,
    d.speciality,
    d.experience_years,
    d.dept_id,
    dep.dept_name,
    dep.location
from silver_doctors d
left join silver_departments dep
    on d.dept_id = dep.dept_id;

select *
from meditek_db.practise_schema.silver_patients
limit 5;
--            STARTING SCD TYPE 2
--          PATIENT
create table meditek_db.practise_schema.dim_patients (
    patient_sk number autoincrement start 1 increment 1,
    patient_id varchar,
    first_name varchar,
    last_name varchar,
    dob date,
    gender varchar,
    phone varchar,
    email varchar,
    national_id varchar,
    city varchar,
    insurance_plan varchar,
    effective_from timestamp_ntz,
    effective_to timestamp_ntz,
    is_current boolean
);
select * from dim_patients;
insert into meditek_db.practise_schema.dim_patients (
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
    effective_from,
    effective_to,
    is_current
)
select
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
    current_timestamp()::timestamp_ntz,
    '9999-01-01 00:00:00'::timestamp_ntz,
    true
from meditek_db.practise_schema.silver_patients;

select
    count(*) as total_patients,
    count_if(is_current = true) as current_patients,
    count_if(is_current = false) as old_patients
from meditek_db.practise_schema.dim_patients;

select
    patient_id,
    first_name,
    city,
    updated_at
from meditek_db.practise_schema.silver_patients
where patient_id = 'P1009';
-- UPDATING IN SILVER PATIENT TABLE
update meditek_db.practise_schema.silver_patients
set
    city = 'Jaipur',
    updated_at = current_timestamp()::timestamp_ntz
where patient_id = 'P1009';
-- EXPRINING OLD RECORD
update meditek_db.practise_schema.dim_patients
set
    effective_to = current_timestamp()::timestamp_ntz,
    is_current = false
where patient_id = 'P1009'
  and is_current = true;

  -- INSERTING NEW RECORD
  insert into meditek_db.practise_schema.dim_patients (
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
    effective_from,
    effective_to,
    is_current
)
select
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
    current_timestamp()::timestamp_ntz,
    '9999-01-01 00:00:00'::timestamp_ntz,
    true
from meditek_db.practise_schema.silver_patients
where patient_id = 'P1009';

select
    patient_sk,
    patient_id,
    first_name,
    city,
    effective_from,
    effective_to,
    is_current
from meditek_db.practise_schema.dim_patients
where patient_id = 'P1009'
order by patient_sk;

select
    patient_sk,
    patient_id,
    first_name,
    city,
    effective_from,
    effective_to,
    is_current
from meditek_db.practise_schema.dim_patients
where patient_id = 'P1009'
  and is_current = false;
  