
-- gold dimension: patient scd type 2

create table if not exists meditekdb.gold_sch.dim_patient_scd2 (
    patient_sk number autoincrement start 1 increment 1,
    patient_id varchar not null,
    first_name varchar,
    last_name varchar,
    dob date,
    gender varchar,
    phone varchar,
    email varchar,
    national_id varchar,
    city varchar,
    insurance_plan varchar,
    hash_diff varchar,
    effective_from timestamp_ntz not null
        default '1900-01-01 00:00:00'::timestamp_ntz,
    effective_to timestamp_ntz not null
        default '9999-12-31 23:59:59'::timestamp_ntz,
    is_current boolean,
    version_no number,
    dw_created_at timestamp_ntz default current_timestamp()
);

-- insert new patient records into dim_patient_scd2

insert into meditekdb.gold_sch.dim_patient_scd2 (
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
    hash_diff,
    effective_from,
    effective_to,
    is_current,
    version_no
)
select
    s.patient_id,
    s.first_name,
    s.last_name,
    s.dob,
    s.gender,
    s.phone,
    s.email,
    s.national_id,
    s.city,
    s.insurance_plan,
    hash(
        s.first_name, s.last_name, s.dob, s.gender, s.phone,
        s.email, s.national_id, s.city, s.insurance_plan
    )::varchar,
    current_timestamp()::timestamp_ntz,
    '9999-12-31 23:59:59'::timestamp_ntz,
    true,
    1
from meditekdb.silver_sch.patients_clean s
where not exists (
    select 1
    from meditekdb.gold_sch.dim_patient_scd2 g
    where g.patient_id = s.patient_id
);

-- verify patient records

select
    patient_id,
    first_name,
    last_name,
    hash_diff,
    effective_from,
    effective_to,
    is_current,
    version_no
from meditekdb.gold_sch.dim_patient_scd2;
