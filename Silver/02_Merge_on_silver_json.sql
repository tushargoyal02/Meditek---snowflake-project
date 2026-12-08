merge into silver_sch.silver_json_01 as S -- target Table
using (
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

from Bronze_sch.bronze_json_01,
lateral flatten(input => raw:diagnosis) as f

qualify row_number() over(partition by visit_id, icd10 order by load_timestamp desc)=1

) as B -- Source Table
on 
    B.visit_id = S.visit_id
    and equal_null(B.visit_id, S.icd10)
when matched 
    then update set
        S.patient_id = B.patient_id,
        S.dept_id = B.dept_id,
        S.doctor_id = B.doctor_id,
        S.visit_type = B.visit_type,
        S.status = B.status,
        S.visit_ts = B.visit_ts,
        S.updated_at = B.updated_at,
        S.amount = B.amount,
        S.currency = B.currency,
        S.insurance_covered = B.insurance_covered,
        S.diagnosis = B.diagnosis,
        S.source_file = B.source_file,
        S.load_timestamp = B.load_timestamp

when not matched
    then insert(
    visit_id,
    patient_id,
    dept_id,
    doctor_id,
    visit_type,
    status,
    visit_ts,
    updated_at,
    amount,
    currency,
    insurance_covered,
    diagnosis,
    icd10,
    source_file,
    load_timestamp
    )
    values(
    B.visit_id,
    B.patient_id,
    B.dept_id,
    B.doctor_id,
    B.visit_type,
    B.status,
    B.visit_ts,
    B.updated_at,
    B.amount,
    B.currency,
    B.insurance_covered,
    B.diagnosis,
    B.icd10,
    B.source_file,
    B.load_timestamp
);
