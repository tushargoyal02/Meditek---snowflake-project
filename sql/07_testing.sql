
-- MEDITEK CSV PROJECT TESTING

-- 1. CHECK BRONZE DATA

select count(*) as departments_count
from meditekdb.bronze_sch.departments_raw;

select count(*) as doctors_count
from meditekdb.bronze_sch.doctors_raw;

select count(*) as patients_count
from meditekdb.bronze_sch.patients_raw;


-- 2. CHECK SILVER DATA

select count(*) as departments_count
from meditekdb.silver_sch.departments;

select count(*) as doctors_count
from meditekdb.silver_sch.doctors;

select count(*) as patients_count
from meditekdb.silver_sch.patients_clean;


-- 3. CHECK GOLD DATA

select count(*) as doctor_dimension_count
from meditekdb.gold_sch.dim_doctor;

select count(*) as patient_dimension_count
from meditekdb.gold_sch.dim_patient_scd2;


-- 4. CHECK SNOWPIPE STATUS

select system$pipe_status(
    'meditekdb.bronze_sch.departments_csv_pipe'
);

select system$pipe_status(
    'meditekdb.bronze_sch.doctors_csv_pipe'
);

select system$pipe_status(
    'meditekdb.bronze_sch.patients_csv_pipe'
);
