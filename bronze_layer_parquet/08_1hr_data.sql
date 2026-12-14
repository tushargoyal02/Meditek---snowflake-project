

-- checking the status of the pipes
select system$pipe_status('Meditekdb.Bronze_sch.PIPE_DEVICE_VITALS');
select system$pipe_status('Meditekdb.Bronze_sch.PIPE_LAB_RESULTS');

-- checking copy history for device vitals
select * from table(
    Information_schema.copy_history(
        table_name => 'EXT_DEVICE_VITALS',
        start_time => dateadd(hour, -1, current_timestamp())
    )
);

-- checking copy history for lab results
select * from table(
    Information_schema.copy_history(
        table_name => 'LAB_RESULTS_RAW',
        start_time => dateadd(hour, -1, current_timestamp())
    )
);