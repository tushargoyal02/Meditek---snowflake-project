create or replace pipe Bronze_sch.json_pipe
auto_ingest = true
as
copy into Bronze_sch.bronze_json_01
from @Bronze_sch.visit_stage/json/visit-2026-11-01.json
file_format=(format_name=json_ff);

desc pipe Bronze_sch.json_pipe;
