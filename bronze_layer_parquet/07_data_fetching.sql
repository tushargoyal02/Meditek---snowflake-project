
-- fetching data from they table 
select
    data:device_id::varchar as device_id,
    data:patient_id::varchar as patient_id,
    data:reading_ts::timestamp_ntz as reading_ts,
    data:heart_rate::number as heart_rate,
    data:spo2::number as spo2,
    data:temp_c::float as temp_c,
    data:bp_sys::number as bp_sys,
    data:bp_dia::number as bp_dia,
    ingestion_file,
    ingestion_time
from bronze_device_vitals;


-- fetching data into lab_result
select
    data:device_id::varchar as device_id,
    data:patient_id::varchar as patient_id,
    data:reading_ts::timestamp_ntz as reading_ts,
    data:heart_rate::number as heart_rate,
    data:spo2::number as spo2,
    data:temp_c::float as temp_c,
    data:bp_sys::number as bp_sys,
    data:bp_dia::number as bp_dia,
    ingestion_file,
    ingestion_time
from bronze_device_vitals;



