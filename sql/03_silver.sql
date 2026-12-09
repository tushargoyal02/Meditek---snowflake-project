
-- silver departments

create table meditek_db.silver_schema.silver_departments (
    dept_id varchar,
    dept_name varchar,
    location varchar
);

merge into meditek_db.silver_schema.silver_departments as target
using (
    select
        dept_id,
        dept_name,
        location
    from meditek_db.bronze_schema.departments_raw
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


-- silver doctors

create table meditek_db.silver_schema.silver_doctors (
    doctor_id varchar,
    doctor_name varchar,
    dept_id varchar,
    speciality varchar,
    experience_years number
);

merge into meditek_db.silver_schema.silver_doctors as target
using (
    select
        doctor_id,
        doctor_name,
        dept_id,
        speciality,
        try_to_number(experience_years) as experience_years
    from meditek_db.bronze_schema.doctors_raw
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
    doctor_id,
    doctor_name,
    dept_id,
    speciality,
    experience_years
)
values (
    source.doctor_id,
    source.doctor_name,
    source.dept_id,
    source.speciality,
    source.experience_years
);


-- silver patients

create table meditek_db.silver_schema.silver_patients (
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

merge into meditek_db.silver_schema.silver_patients as target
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
    from meditek_db.bronze_schema.patients_raw
    qualify row_number() over (
        partition by patient_id
        order by
            try_to_timestamp_ntz(updated_at) desc nulls last,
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
    updated_at
)
values (
    source.patient_id,
    source.first_name,
    source.last_name,
    source.dob,
    source.gender,
    source.phone,
    source.email,
    source.national_id,
    source.city,
    source.insurance_plan,
    source.updated_at
);
