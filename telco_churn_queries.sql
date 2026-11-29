-- Telco churn: SQL analysis using CTEs and window functions (SQLite 3.25+)
-- Table: telco (loaded from WA_Fn-UseC_-Telco-Customer-Churn.csv by run_queries.py)

-- Query 1: Churn by contract with share of all churn and churn-rate rank
WITH seg AS (
    SELECT Contract,
           COUNT(*) AS customers,
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned
    FROM telco
    GROUP BY Contract
)
SELECT Contract,
       customers,
       churned,
       ROUND(100.0 * churned / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned / SUM(churned) OVER (), 1) AS share_of_all_churn_pct,
       RANK() OVER (ORDER BY 1.0 * churned / customers DESC) AS churn_rank
FROM seg
ORDER BY churn_rank;

-- Query 2: Top 5 highest-churn segments across five dimensions (segments with 500+ customers)
WITH segs AS (
    SELECT 'Contract' AS dimension, Contract AS segment, COUNT(*) AS customers,
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned FROM telco GROUP BY Contract
    UNION ALL
    SELECT 'PaymentMethod', PaymentMethod, COUNT(*),
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) FROM telco GROUP BY PaymentMethod
    UNION ALL
    SELECT 'InternetService', InternetService, COUNT(*),
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) FROM telco GROUP BY InternetService
    UNION ALL
    SELECT 'TechSupport', TechSupport, COUNT(*),
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) FROM telco GROUP BY TechSupport
    UNION ALL
    SELECT 'OnlineSecurity', OnlineSecurity, COUNT(*),
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) FROM telco GROUP BY OnlineSecurity
),
ranked AS (
    SELECT dimension, segment, customers, churned,
           ROUND(100.0 * churned / customers, 2) AS churn_rate_pct,
           RANK() OVER (ORDER BY 1.0 * churned / customers DESC) AS rnk
    FROM segs
    WHERE customers >= 500
)
SELECT rnk, dimension, segment, customers, churned, churn_rate_pct
FROM ranked
WHERE rnk <= 5
ORDER BY rnk;

-- Query 3: Churn by tenure band (CTE with CASE bucketing)
WITH banded AS (
    SELECT CASE
               WHEN tenure <= 12 THEN '1) 0-12 months'
               WHEN tenure <= 24 THEN '2) 13-24 months'
               WHEN tenure <= 48 THEN '3) 25-48 months'
               ELSE '4) 49+ months'
           END AS tenure_band,
           Churn
    FROM telco
)
SELECT tenure_band,
       COUNT(*) AS customers,
       SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
       ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM banded
GROUP BY tenure_band
ORDER BY tenure_band;

-- Query 4: Churn rate by monthly-charges quartile (NTILE window function)
WITH quartiles AS (
    SELECT MonthlyCharges, Churn,
           NTILE(4) OVER (ORDER BY MonthlyCharges) AS charge_quartile
    FROM telco
)
SELECT charge_quartile,
       ROUND(MIN(MonthlyCharges), 2) AS min_charge,
       ROUND(MAX(MonthlyCharges), 2) AS max_charge,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM quartiles
GROUP BY charge_quartile
ORDER BY charge_quartile;

-- Query 5: Highest-churn payment method within each contract type (ROW_NUMBER with PARTITION BY)
WITH combo AS (
    SELECT Contract, PaymentMethod,
           COUNT(*) AS customers,
           SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned
    FROM telco
    GROUP BY Contract, PaymentMethod
),
ranked AS (
    SELECT *,
           ROUND(100.0 * churned / customers, 2) AS churn_rate_pct,
           ROW_NUMBER() OVER (PARTITION BY Contract ORDER BY 1.0 * churned / customers DESC) AS rn
    FROM combo
)
SELECT Contract, PaymentMethod, customers, churned, churn_rate_pct
FROM ranked
WHERE rn = 1
ORDER BY Contract;
