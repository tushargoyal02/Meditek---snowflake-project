
-- gold dimension: doctor

create table if not exists meditekdb.gold_sch.dim_doctor (
    doctor_id varchar,
    doctor_name varchar,
    speciality varchar,
    experience_years number,
    dept_id varchar,
    dept_name varchar,
    location varchar
);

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
