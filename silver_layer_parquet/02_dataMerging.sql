merge into parquetS.silver_lab_results t using (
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
        data:collected_ts::timestamp_ntz as collected_ts,
        data:updated_at::timestamp_ntz as updated_at,
        ingestion_file as src_file,
        ingestion_time
    from
        parquetB.bronze_lab_results
    where
        data:lab_id is not null qualify row_number() over (
            partition by trim(data:lab_id::varchar)
            order by
                data:updated_at::timestamp_ntz desc,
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
