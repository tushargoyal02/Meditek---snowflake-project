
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
        default '1900-01-01 00:00:00',
    effective_to timestamp_ntz not null
        default '9999-12-31 23:59:59',
    is_current boolean,
    version_no number,
    dw_created_at timestamp_ntz default current_timestamp()
);
