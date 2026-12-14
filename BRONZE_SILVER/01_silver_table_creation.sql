 -- Silver Schema Work
use schema Silver_sch;

create or replace table silver_sch.visits
(
    visit_id VARCHAR,
    patient_id VARCHAR,
    dept_id VARCHAR,
    doctor_id VARCHAR,
    visit_type VARCHAR,
    status VARCHAR,
    visit_ts TIMESTAMP_NTZ,
    updated_at TIMESTAMP_NTZ,
    amount NUMBER(10,2),
    currency VARCHAR,
    insurance_covered BOOLEAN,
    diagnosis VARCHAR,
    icd10 VARCHAR,
    source_file VARCHAR,
    load_timestamp TIMESTAMP_NTZ
);