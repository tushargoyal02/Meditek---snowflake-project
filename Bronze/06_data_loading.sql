copy into Bronze_sch.bronze_json_01
        (raw, source_file, load_timestamp)
from (
    select 
        $1, 
        metadata$filename,
        current_timestamp() :: timestamp_ntz
from @Bronze_sch.visit_stage/
)
files = ('visit-2026-11-01.json')
file_format =(format_name=json_ff);
