create or replace pipe visitdb.bronze.json_01_pipe
auto_ingest=true
as copy into visitdb.bronze.bronze_json_01
(raw,source_file,load_timestamp)
from(select $1,
metadata$filename,
current_timestamp():: timestamp_ntz
from @visitdb.bronze.visit_stage/json/
)
file_format=(format_name=json_ff);
copy into visitdb.bronze.bronze_json_01
        (raw, source_file, load_timestamp)
from (
    select 
        $1, 
        metadata$filename,
        current_timestamp() :: timestamp_ntz
from @visitdb.bronze.visit_stage/
)
files = ('visit-2026-11-01.json')
file_format =(format_name=json_ff);