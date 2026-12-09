
-- gold dimension: doctors

create table meditek_db.gold_schema.dim_doctors (
    doctor_id varchar,
    doctor_name varchar,
    speciality varchar,
    experience_years number,
    dept_id varchar,
    dept_name varchar,
    location varchar
);

insert into meditek_db.gold_schema.dim_doctors (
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
from meditek_db.silver_schema.silver_doctors d
left join meditek_db.silver_schema.silver_departments dep
    on d.dept_id = dep.dept_id;


-- gold dimension: patients (scd type 2)

create table meditek_db.gold_schema.dim_patients (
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

insert into meditek_db.gold_schema.dim_patients (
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
from meditek_db.silver_schema.silver_patients;
