create or replace pipe Bronze_sch.json_pipe
auto_ingest = true
as
copy into Bronze_sch.bronze_json_01
    (raw, source_file, load_timestamp)
from (
    select 
        $1,
        metadata$filename, 
        current_timestamp() :: timestamp_ntz
from @Bronze_sch.visit_stage/json/
)
file_format=(format_name=json_ff);

desc pipe Bronze_sch.json_pipe;
