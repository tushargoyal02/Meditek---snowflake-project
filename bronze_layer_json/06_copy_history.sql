select * from table(
    Information_schema.copy_history(
        table_name => 'Bronze_sch.visits_raw',
        start_time => dateadd(hour, -1, current_timestamp())
    )
);
