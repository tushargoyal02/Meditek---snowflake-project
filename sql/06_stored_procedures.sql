-- CREATE BRONZE TO SILVER AND SILVER TO GOLD PROCEDURES

use role accountadmin;
use database meditekdb;

-- PROCEDURE 1: BRONZE TO SILVER

create or replace procedure meditekdb.silver_sch.sp_load_silver()
returns varchar
language sql
execute as caller
as
$$
begin

    -- DEPARTMENTS MERGE

    merge into meditekdb.silver_sch.departments as target
    using (
        select dept_id, dept_name, location
        from meditekdb.bronze_sch.departments_raw
        qualify row_number() over (
            partition by dept_id order by loaded_at desc
        ) = 1
    ) as source
    on target.dept_id = source.dept_id

    when matched then update set
        target.dept_name = source.dept_name,
        target.location = source.location

    when not matched then insert (
        dept_id, dept_name, location
    )
    values (
        source.dept_id, source.dept_name, source.location
    );


    -- DOCTORS MERGE

    merge into meditekdb.silver_sch.doctors as target
    using (
        select
            doctor_id,
            doctor_name,
            dept_id,
            speciality,
            try_to_number(experience_years) as experience_years
        from meditekdb.bronze_sch.doctors_raw
        qualify row_number() over (
            partition by doctor_id order by loaded_at desc
        ) = 1
    ) as source
    on target.doctor_id = source.doctor_id

    when matched then update set
        target.doctor_name = source.doctor_name,
        target.dept_id = source.dept_id,
        target.speciality = source.speciality,
        target.experience_years = source.experience_years

    when not matched then insert (
        doctor_id, doctor_name, dept_id, speciality, experience_years
    )
    values (
        source.doctor_id, source.doctor_name, source.dept_id,
        source.speciality, source.experience_years
    );


    -- PATIENTS MERGE WITH AUDIT COLUMNS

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
            try_to_timestamp_ntz(updated_at) as updated_at,
            hash(
                first_name, last_name, try_to_date(dob),
                gender, phone, email, national_id,
                city, insurance_plan
            )::varchar as hash_diff,
            src_file
        from meditekdb.bronze_sch.patients_raw
        qualify row_number() over (
            partition by patient_id
            order by try_to_timestamp_ntz(updated_at) desc nulls last,
                     loaded_at desc
        ) = 1
    ) as source
    on target.patient_id = source.patient_id

    when matched and (
        target.updated_at is null
        or source.updated_at > target.updated_at
    ) then update set
        target.first_name = source.first_name,
        target.last_name = source.last_name,
        target.dob = source.dob,
        target.gender = source.gender,
        target.phone = source.phone,
        target.email = source.email,
        target.national_id = source.national_id,
        target.city = source.city,
        target.insurance_plan = source.insurance_plan,
        target.updated_at = source.updated_at,
        target.hash_diff = source.hash_diff,
        target.src_file = source.src_file,
        target.silver_loaded_at = current_timestamp()::timestamp_ntz

    when not matched then insert (
        patient_id, first_name, last_name, dob, gender,
        phone, email, national_id, city, insurance_plan,
        updated_at, hash_diff, src_file, silver_loaded_at
    )
    values (
        source.patient_id, source.first_name, source.last_name,
        source.dob, source.gender, source.phone, source.email,
        source.national_id, source.city, source.insurance_plan,
        source.updated_at, source.hash_diff, source.src_file,
        current_timestamp()::timestamp_ntz
    );

    return 'bronze to silver load completed';

end;
$$;


-- PROCEDURE 2: SILVER TO GOLD WITH SCD TYPE 2

create or replace procedure meditekdb.gold_sch.sp_load_gold()
returns varchar
language sql
execute as caller
as
$$
begin

    -- DOCTOR DIMENSION MERGE

    merge into meditekdb.gold_sch.dim_doctor as target
    using (
        select
            d.doctor_id,
            d.doctor_name,
            d.speciality,
            d.experience_years,
            d.dept_id,
            dep.dept_name,
            dep.location
        from meditekdb.silver_sch.doctors d
        left join meditekdb.silver_sch.departments dep
            on d.dept_id = dep.dept_id
    ) as source
    on target.doctor_id = source.doctor_id

    when matched then update set
        target.doctor_name = source.doctor_name,
        target.speciality = source.speciality,
        target.experience_years = source.experience_years,
        target.dept_id = source.dept_id,
        target.dept_name = source.dept_name,
        target.location = source.location

    when not matched then insert (
        doctor_id, doctor_name, speciality,
        experience_years, dept_id, dept_name, location
    )
    values (
        source.doctor_id, source.doctor_name, source.speciality,
        source.experience_years, source.dept_id,
        source.dept_name, source.location
    );


    -- EXPIRE CHANGED PATIENT RECORDS

    update meditekdb.gold_sch.dim_patient_scd2 as target
    set
        effective_to = current_timestamp()::timestamp_ntz,
        is_current = false
    from meditekdb.silver_sch.patients_clean as source
    where target.patient_id = source.patient_id
      and target.is_current = true
      and target.hash_diff is distinct from source.hash_diff;


    -- INSERT NEW PATIENT VERSIONS

    insert into meditekdb.gold_sch.dim_patient_scd2 (
        patient_id, first_name, last_name, dob, gender,
        phone, email, national_id, city, insurance_plan,
        hash_diff, effective_from, effective_to,
        is_current, version_no
    )
    select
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
        source.hash_diff,
        current_timestamp()::timestamp_ntz,
        '9999-12-31 23:59:59'::timestamp_ntz,
        true,
        coalesce((
            select max(g.version_no)
            from meditekdb.gold_sch.dim_patient_scd2 g
            where g.patient_id = source.patient_id
        ), 0) + 1
    from meditekdb.silver_sch.patients_clean source
    where not exists (
        select 1
        from meditekdb.gold_sch.dim_patient_scd2 target
        where target.patient_id = source.patient_id
          and target.is_current = true
    );

    return 'silver to gold load completed';

end;
$$;