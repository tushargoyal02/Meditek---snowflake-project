
-- for devices_result stream
create stream if not exists parquetS.parquet_stream on table parquetS.silver_device_vitals;



-- for lab_result stream
create stream if not exists parquetS.parquet_stream2 on table parquetS.silver_lab_results;