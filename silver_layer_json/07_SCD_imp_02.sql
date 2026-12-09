CREATE OR REPLACE PROCEDURE silver_sch.scd_type2_procedure()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN

    BEGIN TRANSACTION;

    -- Step 1: Expire old records
    UPDATE silver_sch.visits T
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
    INSERT INTO silver_sch.visits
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
