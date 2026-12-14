
-- departments bronze

create table if not exists meditekdb.bronze_sch.departments_raw (
    dept_id varchar(50),
    dept_name varchar,
    location varchar,
    src_file varchar,
    loaded_at timestamp_ntz default current_timestamp()
);

-- load departments csv

copy into meditekdb.bronze_sch.departments_raw
(
    dept_id,
    dept_name,
    location,
    src_file,
    loaded_at
)
from (
    select
        $1,
        $2,
        $3,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    -- USE THE ACTUAL PROJECT STAGE

from @meditekdb.bronze_sch.s3_integration/departments.csv
)
file_format = (
    format_name = 'meditekdb.bronze_sch.meditek_csv_format'
)
on_error = 'abort_statement';
