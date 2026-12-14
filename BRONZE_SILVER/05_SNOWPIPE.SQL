 create or replace pipe Bronze_sch.json_pipe
auto_ingest=true
as copy into Bronze_sch.visits_raw
(raw,source_file,load_timestamp)
from(select $1,
metadata$filename,
current_timestamp():: timestamp_ntz
from @Bronze_sch.Meditek_stage/json/
)
file_format=(format_name=json_ff);


copy into Bronze_sch.visits_raw
        (raw, source_file, load_timestamp)
from (
    select 
        $1, 
        metadata$filename,
        current_timestamp() :: timestamp_ntz
from @Bronze_sch.Meditek_stage/
)
files = ('visit-2026-11-01.json')
file_format =(format_name=json_ff);
