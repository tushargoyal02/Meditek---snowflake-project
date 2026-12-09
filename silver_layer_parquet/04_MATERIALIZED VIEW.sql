
-- creating materialized view on Silver_sch.LAB_RESULTS in Gold_sch
CREATE OR REPLACE MATERIALIZED VIEW MV_LAB_ABNORMAL_SUMMARY AS
SELECT
    test_code,
    abnormal_flag,
    count(*) as result_count,
    avg(result_value) as avg_value,
    max(result_value) as max_value
FROM Meditekdb.Silver_sch.LAB_RESULTS
GROUP BY test_code, abnormal_flag;
