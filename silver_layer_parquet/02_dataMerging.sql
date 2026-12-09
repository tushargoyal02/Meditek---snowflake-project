
-- merge data into Silver_sch.DEVICE_VITALS
merge into Meditekdb.Silver_sch.DEVICE_VITALS as t using (
    select
        trim(data:device_id::varchar) as device_id,
        trim(data:patient_id::varchar) as patient_id,
        iff(
            try_to_number(data:reading_ts::varchar) is not null,
            to_timestamp_ntz(data:reading_ts::number, 6),
            try_to_timestamp_ntz(data:reading_ts::varchar)
        ) as reading_ts,
        try_to_number(data:heart_rate::varchar) as heart_rate,
        try_to_number(data:spo2::varchar) as spo2,
        try_to_double(data:temp_c::varchar) as temp_c,
        try_to_number(data:bp_sys::varchar) as bp_sys,
        try_to_number(data:bp_dia::varchar) as bp_dia,
        ingestion_file as src_file,
        ingestion_time
    from
        Meditekdb.Bronze_sch.EXT_DEVICE_VITALS
    where
        data:device_id is not null
        and data:reading_ts is not null qualify row_number() over (
            partition by trim(data:device_id::varchar),
            reading_ts
            order by
                ingestion_time desc
        ) = 1
) s on t.device_id = s.device_id
and t.reading_ts = s.reading_ts
when matched then
update
set
    t.patient_id = s.patient_id,
    t.heart_rate = s.heart_rate,
    t.spo2 = s.spo2,
    t.temp_c = s.temp_c,
    t.bp_sys = s.bp_sys,
    t.bp_dia = s.bp_dia,
    t.src_file = s.src_file,
    t.ingestion_time = s.ingestion_time,
    t.silver_loaded_at = current_timestamp()
    when not matched then
insert
    (
        device_id,
        patient_id,
        reading_ts,
        heart_rate,
        spo2,
        temp_c,
        bp_sys,
        bp_dia,
        src_file,
        ingestion_time
    )
values
    (
        s.device_id,
        s.patient_id,
        s.reading_ts,
        s.heart_rate,
        s.spo2,
        s.temp_c,
        s.bp_sys,
        s.bp_dia,
        s.src_file,
        s.ingestion_time
    );


-- data merging into Silver_sch.LAB_RESULTS
    merge into Meditekdb.Silver_sch.LAB_RESULTS t using (
        select
            trim(data:lab_id::varchar) as lab_id,
            trim(data:visit_id::varchar) as visit_id,
            trim(data:patient_id::varchar) as patient_id,
            upper(trim(data:test_code::varchar)) as test_code,
            trim(data:test_name::varchar) as test_name,
            try_to_double(data:result_value::varchar) as result_value,
            trim(data:unit::varchar) as unit,
            try_to_double(data:ref_low::varchar) as ref_low,
            try_to_double(data:ref_high::varchar) as ref_high,
            upper(trim(data:abnormal_flag::varchar)) as abnormal_flag,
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
            ingestion_file as src_file,
            ingestion_time
        from
            Meditekdb.Bronze_sch.LAB_RESULTS_RAW
        where
            data:lab_id is not null qualify row_number() over (
                partition by trim(data:lab_id::varchar)
                order by
                    updated_at desc,
                    ingestion_time desc
            ) = 1
    ) s on t.lab_id = s.lab_id
    when matched
    and (
        t.updated_at is null
        or s.updated_at >= t.updated_at
    ) then
update
set
    t.visit_id = s.visit_id,
    t.patient_id = s.patient_id,
    t.test_code = s.test_code,
    t.test_name = s.test_name,
    t.result_value = s.result_value,
    t.unit = s.unit,
    t.ref_low = s.ref_low,
    t.ref_high = s.ref_high,
    t.abnormal_flag = s.abnormal_flag,
    t.collected_ts = s.collected_ts,
    t.updated_at = s.updated_at,
    t.src_file = s.src_file,
    t.ingestion_time = s.ingestion_time,
    t.silver_loaded_at = current_timestamp()
    when not matched then
insert
    (
        lab_id,
        visit_id,
        patient_id,
        test_code,
        test_name,
        result_value,
        unit,
        ref_low,
        ref_high,
        abnormal_flag,
        collected_ts,
        updated_at,
        src_file,
        ingestion_time
    )
values
    (
        s.lab_id,
        s.visit_id,
        s.patient_id,
        s.test_code,
        s.test_name,
        s.result_value,
        s.unit,
        s.ref_low,
        s.ref_high,
        s.abnormal_flag,
        s.collected_ts,
        s.updated_at,
        s.src_file,
        s.ingestion_time
    );