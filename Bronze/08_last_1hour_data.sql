select system$pipe_status('Bronze_sch.json_pipe');

select * from table(
    Information_schema.copy_history(
        table_name => 'Bronze_sch.bronze_json_01',
        start_time => dateadd(hour, -1, current_timestamp())
    )
);
