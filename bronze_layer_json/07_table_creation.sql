create or replace table Bronze_sch.visits_raw(
    raw variant,
    source_file varchar(50),
    load_timestamp timestamp_ntz default current_timestamp
);
