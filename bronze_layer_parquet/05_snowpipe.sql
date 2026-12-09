
-- creating pipe for device vitals
create or replace pipe parquet_pipe
auto_ingest = true
as
copy into Meditekdb.Bronze_sch.EXT_DEVICE_VITALS
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @Meditekdb.Bronze_sch.Meditek_stage/
)
file_format = (format_name = Meditekdb.Bronze_sch.ff_parquet);

-- creating pipe for lab_results
create or replace pipe parquet_pipe2
auto_ingest = true
as
copy into Meditekdb.Bronze_sch.LAB_RESULTS_RAW
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @Meditekdb.Bronze_sch.Meditek_stage/
)
pattern = '.*lab_results.*[.]parquet'
file_format = (format_name = Meditekdb.Bronze_sch.ff_parquet);

desc pipe PIPE_DEVICE_VITALS;
desc pipe PIPE_LAB_RESULTS;


