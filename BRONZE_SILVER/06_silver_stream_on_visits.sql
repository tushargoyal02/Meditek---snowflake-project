create or replace stream  silver_sch.silver_json_stream
on table silver_sch.visits;
SELECT *
FROM  silver_sch.visits
LIMIT 5;

UPDATE  silver_sch.visits
SET DIAGNOSIS = 'FEVER'

WHERE VISIT_ID ='V5001'
AND ICD10 = 'I10';
SELECT VISIT_ID,DIAGNOSIS,METADATA$ACTION,METADATA$ISUPDATE,METADATA$ROW_ID FROM
 silver_sch.silver_json_stream;
