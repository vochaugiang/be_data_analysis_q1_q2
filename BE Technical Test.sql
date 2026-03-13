---------Q1. TRACKING MONTHLY PERFORMANCE INCLUDING GMV/ ORDER/ USER
----- Naming raw data table as `be_raw_data_table`

WITH
raw_data
AS
(
SELECT 
        DATE_TRUNC(order_created_at, MONTH) AS FirstDate
        ,FORMAT_DATE('%Y%m', order_created_at) AS MonthYear
        , SUM(gross_fare) AS GMV_gross
        , SUM(CASE WHEN order_status = 'paid' THEN net_fare END) AS GMV_net
        , COUNT(DISTINCT order_id) AS Order_Count
        , COUNT(DISTINCT user_id) AS User_Count

FROM `be_raw_data_table`
GROUP BY 1,2
ORDER BY 1 ASC
)

--------- Q2. USER RETENTION COHORT

, raw_customer_sales
AS
(
SELECT
    DATE_TRUNC(order_created_at, MONTH) AS FirstDate
    , user_id
    , SUM(gross_fare) AS gross_fare
FROM `be_raw_data_table`
GROUP BY 1,2
HAVING SUM(gross_fare) > 0
)

, remark_first_purchase
AS
(
SELECT 
    user_id
    , MIN(FirstDate) AS Cohort_FirstDate
    , FORMAT_DATE('%Y',MIN(FirstDate)) AS Cohort_Year
    , FORMAT_DATE('%m', MIN(FirstDate)) AS Cohort_Month
    
FROM raw_customer_sales
)

, raw_retention_table1
AS
(
SELECT 
    a.*
    , FORMAT_DATE('%Y', FirstDate) AS Purchased_Year
    , FORMAT_DATE('%m', FirstDate) AS Purchased_Month
    , Cohort_Year
    , Cohort_Month

FROM raw_customer_sales a
INNER JOIN remark_first_purchase b ON a.user_id = b.user_id
)

, raw_retention_table2
AS
(
SELECT 
    *
    , (CAST(Purchased_Year AS INT64) - CAST (Cohort_Year AS INT64))*12 + (CAST(Purchased_Month AS INT64) - CAST (Cohort_Month AS INT64)) + 1 AS Cohort_Index

FROM raw_retention_table1
)

, retention_table
AS
(
SELECT 
  DISTINCT user_id
  , Cohort_FirstDate
  , Cohort_Index
FROM raw_retention_table2
)

, cohort_pivot AS 
(
SELECT
    Cohort_FirstDate,
    COUNT(CASE WHEN Cohort_Index = 1 THEN user_id END) AS M1,
    COUNT(CASE WHEN Cohort_Index = 2 THEN user_id END) AS M2,
    COUNT(CASE WHEN Cohort_Index = 3 THEN user_id END) AS M3,
    COUNT(CASE WHEN Cohort_Index = 4 THEN user_id END) AS M4,
    COUNT(CASE WHEN Cohort_Index = 5 THEN user_id END) AS M5,
    COUNT(CASE WHEN Cohort_Index = 6 THEN user_id END) AS M6,
    COUNT(CASE WHEN Cohort_Index = 7 THEN user_id END) AS M7,
    COUNT(CASE WHEN Cohort_Index = 8 THEN user_id END) AS M8,
    COUNT(CASE WHEN Cohort_Index = 9 THEN user_id END) AS M9,
    COUNT(CASE WHEN Cohort_Index = 10 THEN user_id END) AS M10,
    COUNT(CASE WHEN Cohort_Index = 11 THEN user_id END) AS M11,
    COUNT(CASE WHEN Cohort_Index = 12 THEN user_id END) AS M12,
  FROM retention_table
  GROUP BY 1
)

SELECT * FROM cohort_pivot
ORDER BY 1 ASC

