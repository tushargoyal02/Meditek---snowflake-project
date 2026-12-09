
-- patients silver

create table if not exists meditekdb.silver_sch.patients_clean (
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

-- merge latest patient records into silver

merge into meditekdb.silver_sch.patients_clean as target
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
    from meditekdb.bronze_sch.patients_raw
    qualify row_number() over (
        partition by patient_id
        order by
            try_to_timestamp_ntz(updated_at) desc nulls last,
            loaded_at desc
    ) = 1
) as source
on target.patient_id = source.patient_id

when matched and (
    target.updated_at is null
    or source.updated_at > target.updated_at
)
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
