use database Meditekdb;
create schema if not exists Silver_sch;
use schema Silver_sch;

-- creating table for device vitals
create table if not exists Meditekdb.Silver_sch.DEVICE_VITALS (
    device_id varchar(50),
    patient_id varchar(50),
    reading_ts timestamp_ntz,
    heart_rate number(10, 0),
    spo2 number(10, 0),
    temp_c float,
    bp_sys number(10, 0),
    bp_dia number(10, 0),
    src_file varchar(200),
    ingestion_time timestamp_ntz,
    silver_loaded_at timestamp_ntz default current_timestamp()
);

-- creating table for lab results
create table if not exists Meditekdb.Silver_sch.LAB_RESULTS (
    lab_id varchar(50),
    visit_id varchar(50),
    patient_id varchar(50),
    test_code varchar(50),
    test_name varchar(200),
    result_value float,
    unit varchar(50),
    ref_low float,
    ref_high float,
    abnormal_flag varchar(20),
    collected_ts timestamp_ntz,
    updated_at timestamp_ntz,
    src_file varchar(200),
    ingestion_time timestamp_ntz,
    silver_loaded_at timestamp_ntz default current_timestamp()
);
