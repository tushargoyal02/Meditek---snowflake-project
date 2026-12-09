copy into VISITDB.BRONZE.bronze_json_01
        (raw, source_file, load_timestamp)
from (
    select 
        $1, 
        metadata$filename,
        current_timestamp() :: timestamp_ntz
from @VISITDB.BRONZE.visit_stage/JSON/
)
files = ('visit-2026-11-01.json')
file_format =(format_name=json_ff);