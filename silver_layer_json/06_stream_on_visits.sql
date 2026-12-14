-- stream on Silver_json table
create or replace stream silver_sch.silver_json_stream
on table silver_sch.visits;

select * from silver_sch.silver_json_stream;

update silver_sch.visits
set diagnosis = 'updated diagnosis'
where visit_id = 'V5001';

select visit_id,
    diagnosis,
    metadata$action,
    metadata$isupdate,
    metadata$row_id
from silver_sch.silver_json_stream;
