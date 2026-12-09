create or replace table silver_sch.visit_diagnosis
(
    visit_id varchar(100),
    icd10 varchar(100),
    description varchar(100)
);

insert into silver_sch.visit_diagnosis
select 
    visit_id,
    icd10,
    diagnosis as description
from silver_sch.silver_json_01;

select visit_id, icd10, description from silver_sch.visit_diagnosis;
