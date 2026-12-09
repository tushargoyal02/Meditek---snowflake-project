
-- doctors silver

create table if not exists meditekdb.silver_sch.doctors (
    doctor_id varchar,
    doctor_name varchar,
    dept_id varchar,
    speciality varchar,
    experience_years number
);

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
