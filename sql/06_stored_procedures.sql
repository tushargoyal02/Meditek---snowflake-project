
-- procedure 1: bronze to silver

create procedure meditek_db.silver_schema.sp_load_silver()
returns varchar
language sql
execute as caller
as
$$
begin

    -- departments merge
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

    -- doctors merge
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

    -- patients merge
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

    return 'bronze to silver load completed';

end;
$$;


-- procedure 2: silver to gold with scd type 2

create procedure meditek_db.gold_schema.sp_load_gold()
returns varchar
language sql
execute as caller
as
$$
begin

    -- doctors dimension merge
    merge into meditek_db.gold_schema.dim_doctors as target
    using (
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
        doctor_id,
        doctor_name,
        speciality,
        experience_years,
        dept_id,
        dept_name,
        location
    )
    values (
        source.doctor_id,
        source.doctor_name,
        source.speciality,
        source.experience_years,
        source.dept_id,
        source.dept_name,
        source.location
    );

    -- expire changed patient records
    update meditek_db.gold_schema.dim_patients as target
    set
        effective_to = current_timestamp()::timestamp_ntz,
        is_current = false
    from meditek_db.silver_schema.silver_patients as source
    where target.patient_id = source.patient_id
      and target.is_current = true
      and (
          target.first_name is distinct from source.first_name
          or target.last_name is distinct from source.last_name
          or target.dob is distinct from source.dob
          or target.gender is distinct from source.gender
          or target.phone is distinct from source.phone
          or target.email is distinct from source.email
          or target.national_id is distinct from source.national_id
          or target.city is distinct from source.city
          or target.insurance_plan is distinct from source.insurance_plan
      );

    -- insert new patient versions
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
        current_timestamp()::timestamp_ntz,
        '9999-01-01 00:00:00'::timestamp_ntz,
        true
    from meditek_db.silver_schema.silver_patients source
    where not exists (
        select 1
        from meditek_db.gold_schema.dim_patients target
        where target.patient_id = source.patient_id
          and target.is_current = true
    );

    return 'silver to gold load completed';

end;
$$;
