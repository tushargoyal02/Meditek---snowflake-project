-- creating view on lab_result
CREATE MATERIALIZED VIEW MV_LAB_ABNORMAL_SUMMARY AS
SELECT test_code , abnormal_flag, count(*) as result_count , avg(result_value) as avg_value , max(result_value) as max_value
FROM silver_lab_results
GROUP BY test_code , abnormal_flag;

-- check view 
select * from MV_LAB_ABNORMAL_SUMMARY;