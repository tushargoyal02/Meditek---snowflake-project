
-- manually loading data into bronze layer for device vitals
copy into Meditekdb.Bronze_sch.EXT_DEVICE_VITALS
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @Meditekdb.Bronze_sch.Meditek_stage/
)
files = ('device_vitals_2026-11-01.parquet')
file_format = (format_name = Meditekdb.Bronze_sch.ff_parquet);


-- manually loading data into bronze layer for lab results
copy into Meditekdb.Bronze_sch.LAB_RESULTS_RAW
    (data, ingestion_file, ingestion_time)
from (
    select
        $1,
        metadata$filename,
        current_timestamp()::timestamp_ntz
    from @Meditekdb.Bronze_sch.Meditek_stage/
)
files = ('lab_results_2026-11-01.parquet')
file_format = (format_name = Meditekdb.Bronze_sch.ff_parquet);

