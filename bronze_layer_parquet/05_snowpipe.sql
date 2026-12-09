-- creating pipe for device vitals
create or replace pipe parquet_pipe
auto_ingest = true
as
copy into bronze_device_vitals
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @parquet/
)
pattern = '.*device_vitals.*[.]parquet'
file_format = (format_name = ff_parquet);

-- creating pipe for lab_result 
create or replace pipe parquet_pipe2
auto_ingest = true
as
copy into bronze_lab_results
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @parquet/
)
pattern = '.*lab_results.*[.]parquet'
file_format = (format_name = ff_parquet);

desc pipe parquet_pipe;


