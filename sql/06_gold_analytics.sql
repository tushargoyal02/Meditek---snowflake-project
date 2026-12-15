
-- GOLD LAYER ANALYTICS

-- 1. DOCTORS BY DEPARTMENT

select
    dept_name,
    count(doctor_id) as total_doctors
from meditekdb.gold_sch.dim_doctor
group by dept_name
order by total_doctors desc;


-- 2. DOCTOR EXPERIENCE BY DEPARTMENT

select
    dept_name,
    round(avg(experience_years), 1) as avg_experience,
    max(experience_years) as max_experience
from meditekdb.gold_sch.dim_doctor
group by dept_name
order by avg_experience desc;


-- 3. PATIENTS BY CITY

select
    city,
    count(patient_id) as total_patients
from meditekdb.gold_sch.dim_patient_scd2
where is_current = true
group by city
order by total_patients desc;


-- 4. PATIENTS BY INSURANCE

select
    insurance_plan,
    count(patient_id) as total_patients
from meditekdb.gold_sch.dim_patient_scd2
where is_current = true
group by insurance_plan
order by total_patients desc;


-- 5. PATIENT DATA QUALITY

select
    count(*) as total_patients,
    count_if(city is null or trim(city) = '') as missing_city,
    count_if(insurance_plan is null or trim(insurance_plan) = '') as missing_insurance
from meditekdb.gold_sch.dim_patient_scd2
where is_current = true;
