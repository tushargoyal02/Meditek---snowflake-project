
-- checking the status of the pipe
select system$pipe_status('parquet_pipe');
select system$pipe_status('parquet_pipe2');
-- checking the status of the pipe for lab results
select * from table(
    Information_schema.copy_history(
        table_name => 'bronze_device_vitals',
        start_time => dateadd(hour, -1, current_timestamp())
    )
);

-- checking the status of the pipe for lab results
select * from table(
    Information_schema.copy_history(
        table_name => 'bronze_lab_results',
        start_time => dateadd(hour, -1, current_timestamp())
    )
);