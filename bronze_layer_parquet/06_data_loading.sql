
-- manully loading data into bronze layer for device vitals
copy into bronze_device_vitals
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @parquet/
)
files = ('device_vitals_2026-11-01.parquet')
file_format = (format_name = ff_parquet);


-- manually loading data into bronze layer for lab results
copy into bronze_lab_results
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @parquet/
)
files = ('lab_results_2026-11-01.parquet')
file_format = (format_name = ff_parquet);

