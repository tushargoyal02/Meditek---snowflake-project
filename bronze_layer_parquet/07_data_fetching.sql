

-- fetching data from EXT_DEVICE_VITALS
select
    data:device_id::varchar as device_id,
    data:patient_id::varchar as patient_id,
    iff(
        try_to_number(data:reading_ts::varchar) is not null,
        to_timestamp_ntz(data:reading_ts::number, 6),
        try_to_timestamp_ntz(data:reading_ts::varchar)
    ) as reading_ts,
    data:heart_rate::number as heart_rate,
    data:spo2::number as spo2,
    data:temp_c::float as temp_c,
    data:bp_sys::number as bp_sys,
    data:bp_dia::number as bp_dia,
    ingestion_file,
    ingestion_time
from Meditekdb.Bronze_sch.EXT_DEVICE_VITALS;


-- fetching data from LAB_RESULTS_RAW
select
    data:lab_id::varchar as lab_id,
    data:visit_id::varchar as visit_id,
    data:patient_id::varchar as patient_id,
    data:test_code::varchar as test_code,
    data:test_name::varchar as test_name,
    data:result_value::float as result_value,
    data:unit::varchar as unit,
    data:ref_low::float as ref_low,
    data:ref_high::float as ref_high,
    data:abnormal_flag::varchar as abnormal_flag,
    iff(
        try_to_number(data:collected_ts::varchar) is not null,
        to_timestamp_ntz(data:collected_ts::number, 6),
        try_to_timestamp_ntz(data:collected_ts::varchar)
    ) as collected_ts,
    iff(
        try_to_number(data:updated_at::varchar) is not null,
        to_timestamp_ntz(data:updated_at::number, 6),
        try_to_timestamp_ntz(data:updated_at::varchar)
    ) as updated_at,
    ingestion_file,
    ingestion_time
from Meditekdb.Bronze_sch.LAB_RESULTS_RAW;



