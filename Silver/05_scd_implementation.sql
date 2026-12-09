-- SCD Type2 Implementation
ALTER table silver_sch.silver_json_01
add column 
    start_date timestamp_ntz,
    end_date timestamp_ntz,
    is_current boolean;

update silver_sch.silver_json_01
set
    start_date = coalesce(load_timestamp, current_timestamp()),
    end_date = NULL,
    is_current = true
where start_date is null;

select 
    visit_id,
    patient_id,
    doctor_id,
    diagnosis,
    icd10,
    start_date,
    end_date,
    is_current
from silver_sch.silver_json_01
order by visit_id;

-- stream on Silver_json table
create or replace stream silver_sch.silver_json_stream
on table silver_sch.silver_json_01;

select * from silver_sch.silver_json_stream;

update silver_sch.silver_json_01
set diagnosis = 'updated diagnosis'
where visit_id = 'V5001';

select visit_id,
    diagnosis,
    metadata$action,
    metadata$isupdate,
    metadata$row_id
from silver_sch.silver_json_stream;


CREATE OR REPLACE PROCEDURE silver_sch.scd_type2_procedure()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN

    BEGIN TRANSACTION;

    -- Step 1: Expire old records
    UPDATE silver_sch.silver_json_01 T
    SET
        END_DATE = CURRENT_TIMESTAMP(),
        IS_CURRENT = FALSE
    FROM silver_sch.silver_json_stream S
    WHERE
        T.VISIT_ID = S.VISIT_ID
        AND S.METADATA$ACTION = 'DELETE'
        AND S.METADATA$ISUPDATE = TRUE
        AND T.IS_CURRENT = TRUE;

    -- Step 2: Insert new records
    INSERT INTO silver_sch.silver_json_01
    (
        VISIT_ID,
        PATIENT_ID,
        DEPT_ID,
        DOCTOR_ID,
        VISIT_TYPE,
        STATUS,
        VISIT_TS,
        DIAGNOSIS,
        ICD10,
        START_DATE,
        END_DATE,
        IS_CURRENT
    )
    SELECT
        VISIT_ID,
        PATIENT_ID,
        DEPT_ID,
        DOCTOR_ID,
        VISIT_TYPE,
        STATUS,
        VISIT_TS,
        DIAGNOSIS,
        ICD10,
        CURRENT_TIMESTAMP(),
        NULL,
        TRUE
    FROM silver_sch.silver_json_stream
    WHERE
        METADATA$ACTION = 'INSERT'
        AND METADATA$ISUPDATE = TRUE;

    COMMIT;

    RETURN 'SCD TYPE 2 EXECUTED SUCCESSFULLY';

EXCEPTION
    WHEN OTHER THEN
        ROLLBACK;
        RETURN 'ERROR: ' || SQLERRM;

END;
$$;

