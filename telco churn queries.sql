-- STEP 1. CREATE A DATABASE
CREATE DATABASE telco_analysis;

-- STEP 2. SELECT A DATABASE
USE telco_analysis;

-- STEP 3. IMPORT THE DATA

-- STEP 4. CHECK WETHER THE TABLE WAS IMPORTED SUCCESFULLY
SELECT *
FROM telco_churn
LIMIT 10;


-- PHASE 1 - INITIAL DATA EXPLORATION --

-- STEP 5. Find out how many customer records are available for analysis.
SELECT COUNT(*) AS total_records
FROM telco_churn;

-- STEP 6. CHECK THE NUMBER OF COLUMNS. Understand the number of variables available for analysis.
SELECT COUNT(*) AS total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'telco_analysis'
AND TABLE_NAME = 'telco_churn';

-- STEP 7. Inspect the column names and data types. Identify the data types of the columns.
DESCRIBE telco_churn;

-- Changed MonthlyCharges data type from double to decimal
ALTER TABLE telco_churn
MODIFY COLUMN MonthlyCharges DECIMAL(10,2);

-- STEP 8. Preview the dataset. Familiarize yourself with the actual values in the dataset.
SELECT *
FROM telco_churn
LIMIT 20;


-- PHASE 2 - DATA QUALITY CHECKS --

-- STEP 9. Check for duplicate customer IDs. Identify customers appearing more than once.
SELECT
    customerID,
    COUNT(*) AS duplicate_count
FROM telco_churn
GROUP BY customerID
HAVING COUNT(*) > 1;

-- STEP 10. Check for missing values. Let's check all important columns. Determine whether important columns contain missing or blank values.
SELECT
    COUNT(*) AS total_records,

    SUM(CASE WHEN customerID IS NULL
        OR TRIM(customerID) = '' THEN 1 ELSE 0 END)
        AS missing_customerID,

    SUM(CASE WHEN gender IS NULL
        OR TRIM(gender) = '' THEN 1 ELSE 0 END)
        AS missing_gender,

    SUM(CASE WHEN tenure IS NULL THEN 1 ELSE 0 END)
        AS missing_tenure,

    SUM(CASE WHEN MonthlyCharges IS NULL THEN 1 ELSE 0 END)
        AS missing_monthly_charges,

    SUM(CASE WHEN TotalCharges IS NULL
        OR TRIM(TotalCharges) = '' THEN 1 ELSE 0 END)
        AS missing_total_charges,

    SUM(CASE WHEN Churn IS NULL
        OR TRIM(Churn) = '' THEN 1 ELSE 0 END)
        AS missing_churn

FROM telco_churn;

-- STEP 11. Check the blank TotalCharges records. Understand why TotalCharges is missing.
SELECT
    customerID,
    tenure,
    MonthlyCharges,
    TotalCharges,
    Churn
FROM telco_churn
WHERE TotalCharges IS NULL
   OR TRIM(TotalCharges) = '';
   
-- Check whether their tenure is zero:
SELECT
    tenure,
    COUNT(*) AS customer_count
FROM telco_churn
WHERE TotalCharges IS NULL
   OR TRIM(TotalCharges) = ''
GROUP BY tenure;

-- STEP 12. Check categorical values. Understand the available categories before grouping customers.
SELECT DISTINCT Contract
FROM telco_churn;

SELECT DISTINCT InternetService
FROM telco_churn;

SELECT DISTINCT PaymentMethod
FROM telco_churn;

SELECT DISTINCT Churn
FROM telco_churn;

SELECT DISTINCT TechSupport
FROM telco_churn;

SELECT DISTINCT OnlineSecurity
FROM telco_churn;

-- STEP 13. Check numerical ranges. Understand the range of customer values and identify potentially unusual numbers.
SELECT
    MIN(tenure) AS minimum_tenure,
    MAX(tenure) AS maximum_tenure,
    AVG(tenure) AS average_tenure,

    MIN(MonthlyCharges) AS minimum_monthly_charges,
    MAX(MonthlyCharges) AS maximum_monthly_charges,
    AVG(MonthlyCharges) AS average_monthly_charges

FROM telco_churn;


-- PHASE 3 - PREPARE DATA FOR NUMERICAL ANALYSIS

-- STEP 14. Convert TotalCharges into a numerical value. 
CREATE TABLE telco_churn_eda AS
SELECT
    customerID,
    gender,
    SeniorCitizen,
    Partner,
    Dependents,
    tenure,
    PhoneService,
    MultipleLines,
    InternetService,
    OnlineSecurity,
    OnlineBackup,
    DeviceProtection,
    TechSupport,
    StreamingTV,
    StreamingMovies,
    Contract,
    PaperlessBilling,
    PaymentMethod,
    MonthlyCharges,

    CAST(
        NULLIF(TRIM(TotalCharges), '')
        AS DECIMAL(10,2)
    ) AS TotalCharges,

    Churn

FROM telco_churn;

-- STEP 16. Check the new analysis table. Check whether TotalCharges is now a decimal data type.
DESCRIBE telco_churn_eda;

-- Check whether the values are displayed correctly.
SELECT *
FROM telco_churn_eda
LIMIT 10;

-- STEP 17. Verify the conversion. To have a separate table that is ready for numerical analysis and calculations.
SELECT
    COUNT(*) AS total_records,

    COUNT(TotalCharges) AS available_total_charges,

    SUM(CASE
        WHEN TotalCharges IS NULL THEN 1
        ELSE 0
    END) AS missing_total_charges
    
FROM telco_churn_eda;


-- PHASE 4 - CUSTOMER CHURN ANALYSIS --

-- STEP 18. Calculate total customers
SELECT
    COUNT(*) AS total_customers
FROM telco_churn_eda;

-- STEP 18. Count customers who stayed and left
SELECT
    Churn,
    COUNT(*) AS customer_count
FROM telco_churn_eda
GROUP BY Churn;

-- STEP 19. Calculate the overall churn rate. This is one of the most important business metrics in this project.
SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate_percentage

FROM telco_churn_eda;


-- STEP 20. Analyze churn by gender.
SELECT
    gender,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY gender
ORDER BY churn_rate DESC;

-- STEP 21. Analyze churn by senior citizen status.
SELECT
    SeniorCitizen,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY SeniorCitizen
ORDER BY churn_rate DESC;

-- STEP 22. Analyze churn by dependents. Determine whether customers with dependents have different churn patterns.
SELECT
    Dependents,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY Dependents
ORDER BY churn_rate DESC;


-- PHASE 5 - CONTRACT AND SUBSCRIPTION ANALYSIS --

-- STEP 23. Analyze churn by contract type.
SELECT
    Contract,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY Contract
ORDER BY churn_rate DESC;

-- STEP 24. Analyze churn by internet service.
SELECT
    InternetService,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY InternetService
ORDER BY churn_rate DESC;

-- STEP 25. Analyze churn by additional services
SELECT
    TechSupport,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY TechSupport
ORDER BY churn_rate DESC;

-- STEP 26. Analyze churn by online security. Compare customer retention between customers who have online security, those who do not, and those without internet service.
SELECT
    OnlineSecurity,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY OnlineSecurity
ORDER BY churn_rate DESC;

-- STEP 27. Analyze churn by payment method
SELECT
    PaymentMethod,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY PaymentMethod
ORDER BY churn_rate DESC;


-- PHASE 6 - TENURE AND FINANCIAL ANALYSIS --

-- STEP 28. Analyze average customer tenure. Compare the average length of customer relationships between customers who stayed and those who left.
SELECT
    Churn,

    COUNT(*) AS total_customers,

    ROUND(AVG(tenure), 2) AS average_tenure_months,

    MIN(tenure) AS minimum_tenure,

    MAX(tenure) AS maximum_tenure

FROM telco_churn_eda
GROUP BY Churn;

-- STEP 29. Group customers by tenure. Identify which customer tenure group has the highest churn rate. This is called customer segmentation.
SELECT
    CASE
        WHEN tenure BETWEEN 0 AND 12
            THEN '0-12 Months'

        WHEN tenure BETWEEN 13 AND 24
            THEN '13-24 Months'

        WHEN tenure BETWEEN 25 AND 48
            THEN '25-48 Months'

        WHEN tenure BETWEEN 49 AND 72
            THEN '49-72 Months'
    END AS tenure_group,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY tenure_group
ORDER BY MIN(tenure);

-- STEP 30. Analyze average monthly charges by churn. Compare monthly charges between customers who stayed and customers who left.
SELECT
    Churn,

    COUNT(*) AS total_customers,

    ROUND(AVG(MonthlyCharges), 2)
        AS average_monthly_charges,

    ROUND(MIN(MonthlyCharges), 2)
        AS minimum_monthly_charges,

    ROUND(MAX(MonthlyCharges), 2)
        AS maximum_monthly_charges

FROM telco_churn_eda
GROUP BY Churn;

-- STEP 31. Analyze average total charges by churn. Compare the accumulated customer charges between the two groups. One important consideration: TotalCharges is influenced by tenure. A customer who stays longer naturally has more opportunities to accumulate charges. Therefore, do not interpret higher total charges as proof of higher customer loyalty.
SELECT
    Churn,

    COUNT(*) AS total_customers,

    ROUND(AVG(TotalCharges), 2)
        AS average_total_charges

FROM telco_churn_eda
GROUP BY Churn;

-- STEP 32. Analyze customer distribution by monthly charge ranges. Determine whether customers in different monthly spending groups have different churn rates. These charge ranges are analyst-defined categories for this particular exploration, not official industry classifications.
SELECT
    CASE
        WHEN MonthlyCharges < 35
            THEN 'Low Charges'

        WHEN MonthlyCharges BETWEEN 35 AND 70
            THEN 'Medium Charges'

        ELSE 'High Charges'
    END AS charge_group,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY charge_group
ORDER BY
    CASE charge_group
        WHEN 'Low Charges' THEN 1
        WHEN 'Medium Charges' THEN 2
        WHEN 'High Charges' THEN 3
    END;
 
 
 -- PHASE 7 - ADDITIONAL BUSINESS ANALYSIS --
 
-- STEP 33. Identify customers with multiple risk characteristics. Investigate a specific customer segment using two conditions.
SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
WHERE Contract = 'Month-to-month'
AND TechSupport = 'No';

-- STEP 34. Compare contract types and payment methods. Compare churn patterns across combinations of contract type and payment method.
SELECT
    Contract,
    PaymentMethod,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda
GROUP BY
    Contract,
    PaymentMethod

ORDER BY churn_rate DESC;

-- STEP 35. Identify the highest-churn customer segments. Identify customer segments with higher churn rates while excluding very small groups.
SELECT
    Contract,
    InternetService,
    TechSupport,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate

FROM telco_churn_eda

GROUP BY
    Contract,
    InternetService,
    TechSupport

HAVING COUNT(*) >= 30

ORDER BY churn_rate DESC;


-- PHASE 8 - SUMMARIZE FINDINGS --

-- STEP 36. Customer churn KPI summary.
SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS churned_customers,

    SUM(CASE
        WHEN Churn = 'No' THEN 1
        ELSE 0
    END) AS retained_customers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate,

    ROUND(
        SUM(CASE
            WHEN Churn = 'No' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS retention_rate,

    ROUND(AVG(MonthlyCharges), 2)
        AS average_monthly_charges,

    ROUND(AVG(tenure), 2)
        AS average_tenure

FROM telco_churn_eda;


-- PHASE 9 - BUSINESS FINDINGS --

-- Initial findings --
-- Overall churn rate - 26.53%
-- Contract with highest churn - Month-to-month
-- Internet service with highest churn - Fiber optic
-- Payment method with highest churn -	Electronic check
-- Do senior citizens have higher churn? -	Yes
-- Does technical support relate to retention?	- Customers with support have lower observed churn
-- Does online security relate to retention? -	Customers with security have lower observed churn

-- Potential business recommendations --
-- 1. Improve early customer retention: Investigate the experience of newly registered customers and identify why some leave early.
-- 2. Review month-to-month subscriptions: Explore incentives for customers to consider longer-term contracts.
-- 3. Investigate fiber optic customer satisfaction: Examine service quality, pricing, and customer complaints.
-- 4. Review electronic check payments: Investigate whether payment convenience or billing experience is contributing to customer churn.
-- 5. Improve customer support availability: Evaluate whether better technical support could improve customer satisfaction and retention.

