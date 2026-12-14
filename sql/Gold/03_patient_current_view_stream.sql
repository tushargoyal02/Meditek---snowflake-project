-- CREATE CURRENT PATIENT VIEW AND GOLD STREAM

create or replace view meditekdb.gold_sch.v_patient_current as
select *
from meditekdb.gold_sch.dim_patient_scd2
where is_current = true;

create stream if not exists meditekdb.gold_sch.s_dim_patient_changes
on table meditekdb.gold_sch.dim_patient_scd2;