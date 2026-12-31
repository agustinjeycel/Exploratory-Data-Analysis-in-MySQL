# Customer Churn Analysis Using MySQL

## 1. Project Overview

This project focuses on analyzing customer churn using SQL in MySQL Workbench. The goal is to understand customer behavior, identify which customer groups are more likely to leave, and find patterns that could help a company improve customer retention.

The analysis uses customer information, subscription details, payment methods, and billing records to explore factors associated with customer churn.

## 2. Business Objectives

- Calculate the overall customer churn and retention rates.
- Identify customer groups with higher churn rates.
- Analyze the relationship between customer tenure and churn.
- Compare churn rates across contract types, internet services, and payment methods.
- Examine customer monthly and total charges.
- Provide insights that could help improve customer retention.

## 3. Dataset

**Dataset:** Telco Customer Churn

**Source:** IBM Telco Customer Churn Sample Dataset

**Records:** 7,043 customers

**Columns:** 21

The dataset contains information about:
- Customer demographics
- Subscription and internet services
- Contract types
- Payment methods
- Monthly and total charges
- Customer tenure
- Churn status

The `Churn` column indicates whether a customer left the company (Yes) or stayed (No).

## 4. Tools Used

- MySQL
- MySQL Workbench
- SQL

## 5. Analysis Process

### Step 1: Initial Data Exploration
- Checked the total number of records and columns.
- Inspected column names and data types.
- Reviewed sample records to understand the dataset.

### Step 2: Data Quality Checks
- Checked for duplicate customer IDs.
- Identified missing and blank values.
- Checked unique values in categorical columns.
- Examined minimum, maximum, and average numerical values.
- Investigated 11 blank TotalCharges records, which were associated with customers having zero months of tenure.

### Step 3: Data Preparation
- Kept the original imported table unchanged as a reference.
- Created a separate analysis table named `telco_churn_eda`.
- Converted TotalCharges from text into DECIMAL(10,2).
- Preserved missing TotalCharges values as NULL.
- Changed MonthlyCharges to DECIMAL(10,2) in the analysis table for financial calculations.

### Step 4: Exploratory Data Analysis
- Calculated the overall customer churn and retention rates.
- Compared churn rates by gender, senior citizen status, and dependents.
- Analyzed churn by contract type, internet service, and payment method.
- Examined technical support and online security subscriptions.
- Compared customer tenure and monthly charges between customers who stayed and those who left.
- Grouped customers into different tenure and monthly charge categories.
- Compared multiple customer characteristics to identify higher-churn segments.

## 6. Key Findings

The analysis revealed the following patterns:

| Analysis | Result |
|---|---:|
| Total customers | 7,043 |
| Customers who stayed | 5,174 |
| Customers who left | 1,869 |
| Overall churn rate | 26.54% |
| Month-to-month contract churn | 42.71% |
| One-year contract churn | 11.27% |
| Two-year contract churn | 2.83% |
| Fiber optic customer churn | 41.89% |
| Electronic check customer churn | 45.29% |
| Senior citizen churn | 41.68% |
| Customers without technical support churn | 41.64% |

### Additional Findings

**Customer Tenure**

- Customers who left had an average tenure of 17.98 months.
- Customers who stayed had an average tenure of 37.57 months.
- Customers with 0–12 months of tenure had a churn rate of approximately 47.44%.

**Monthly Charges**

- Customers who left had an average monthly charge of $74.44.
- Customers who stayed had an average monthly charge of $61.27.

These findings show differences in customer behavior and subscription patterns between customers who stayed and those who left.

## 7. Business Recommendations

Based on the findings, the following areas could be investigated:

1. **Customer Retention:** Focus on improving the experience of new customers, especially during their first year.

2. **Contract Subscriptions:** Investigate why month-to-month customers have higher churn rates and consider incentives for longer-term subscriptions.

3. **Internet Services:** Review the service experience and pricing of fiber optic customers.

4. **Payment Methods:** Investigate whether billing experience or payment convenience contributes to the higher churn among electronic check users.

5. **Customer Support:** Evaluate whether improving technical support availability could help improve customer retention.

These recommendations are based on observed patterns and would require further investigation to identify the actual causes of churn.

## 8. SQL Skills Applied

- SELECT and DISTINCT
- WHERE and ORDER BY
- GROUP BY and HAVING
- COUNT, SUM, AVG, MIN, and MAX
- CASE WHEN
- Aggregate functions
- Conditional filtering
- Data type conversion using CAST
- NULLIF and TRIM
- ALTER TABLE
- CREATE TABLE
- Customer segmentation
- KPI calculations

## 9. Conclusion

This project helped me practice using SQL to explore customer data, calculate important business metrics, and identify patterns associated with customer churn.

The analysis showed that month-to-month contracts, electronic check payments, and shorter customer tenure were associated with higher churn rates.

Through this project, I gained practical experience in data exploration, data preparation, customer segmentation, and communicating business findings using MySQL.
