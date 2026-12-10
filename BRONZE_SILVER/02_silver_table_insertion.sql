insert into silver_sch.visits
select 
    raw:visit_id::VARCHAR AS visit_id,
    raw:patient_id::VARCHAR AS patient_id,
    raw:dept_id::VARCHAR AS dept_id,
    raw:doctor_id::VARCHAR AS doctor_id,

    raw:visit_type::VARCHAR AS visit_type,
    raw:status::VARCHAR AS status,

    raw:visit_ts::TIMESTAMP_NTZ AS visit_ts,
    raw:updated_at::TIMESTAMP_NTZ AS updated_at,

    raw:billing.amount::NUMBER(10,2) AS amount,
    raw:billing.currency::VARCHAR AS currency,
    raw:billing.insurance_covered::BOOLEAN AS insurance_covered,

    f.value:description::VARCHAR AS diagnosis,
    f.value:icd10::VARCHAR AS icd10,

    source_file,
    load_timestamp

from  Bronze_sch.visits_raw,
lateral flatten(input => raw:diagnosis) as f;

select * from  silver_sch.visits;