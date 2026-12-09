
-- departments silver

create table if not exists meditekdb.silver_sch.departments (
    dept_id varchar,
    dept_name varchar,
    location varchar
);

merge into meditekdb.silver_sch.departments as target
using (
    select
        dept_id,
        dept_name,
        location
    from meditekdb.bronze_sch.departments_raw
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
