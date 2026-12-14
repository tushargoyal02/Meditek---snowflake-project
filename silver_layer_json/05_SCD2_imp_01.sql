ALTER table silver_sch.visits
add column 
    start_date timestamp_ntz,
    end_date timestamp_ntz,
    is_current boolean;

update silver_sch.visits
set
    start_date = coalesce(load_timestamp, current_timestamp()),
    end_date = NULL,
    is_current = true
where start_date is null;

select 
    visit_id,
    patient_id,
    doctor_id,
    diagnosis,
    icd10,
    start_date,
    end_date,
    is_current
from silver_sch.visits
order by visit_id;
