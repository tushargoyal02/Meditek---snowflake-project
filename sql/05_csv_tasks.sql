
-- CREATE AUTOMATED SILVER AND GOLD TASKS

-- 1. SILVER TASK

create task if not exists meditekdb.silver_sch.load_silver_task
    warehouse = compute_wh
    schedule = '1 minute'
as
call meditekdb.silver_sch.sp_load_silver();


-- 2. GOLD TASK

create task if not exists meditekdb.silver_sch.load_gold_task
    warehouse = compute_wh
    after meditekdb.silver_sch.load_silver_task
as
call meditekdb.gold_sch.sp_load_gold();


-- 3. ACTIVATE TASKS

alter task meditekdb.silver_sch.load_gold_task resume;

alter task meditekdb.silver_sch.load_silver_task resume;
