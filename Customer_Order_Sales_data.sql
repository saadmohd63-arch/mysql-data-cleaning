-- ============================================================
-- PROJECT    : Customer order sales - Data Cleaning
-- DATASET    : Sales and Customer Data
-- AUTHOR     : Mohammad Saad Aqeel
-- TOOL       : MYSQL (DATAGRIP)
-- DATE       : 2026
-- DESCRIPTION: This project performs end-to-end data cleaning on a retail
--              sales dataset containing customer demographics and transaction
--              records from 10 shopping malls in Istanbul, Turkey.
--              The dataset consists of 2 tables — customer_data and
--              sales_data — with 99,457 rows each, covering sales
--              transactions between 2021 and 2023.
--              Exploration was conducted on every column across both
--              tables to identify data quality issues including NULL
--              values, incorrect data types, duplicates, invalid numeric
--              values, inconsistent text, and date format problems.
--              All cleaning decisions are documented with full reasoning
--              to ensure transparency and reproducibility.
-- ============================================================
-- SECTION 1 — DATABASE SETUP
-- ============================================================

CREATE DATABASE IF NOT EXISTS customers_order;
USE customers_order;

-- ============================================================
-- SECTION 2 — EXPLORATION: customer_data
-- ============================================================


-- ---------------------------------
-- Preview Data
-- ---------------------------------

SELECT *
FROM customer_data
LIMIT 10;

-- ---------------------------------
-- Check Structure
-- ---------------------------------

DESCRIBE customer_data;

-- ---------------------------------
-- Check Row Count
-- ---------------------------------

SELECT COUNT(*) AS total_rows
FROM customer_data;

-- ---------------------------------
-- Check Columns Count
-- ---------------------------------

SELECT COUNT(*) AS total_columns
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'customers_order'
AND TABLE_NAME = 'customer_data';

-- ---------------------------------
-- Check NULL Values
-- ---------------------------------

SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS null_customer,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END ) AS null_gender,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END ) AS null_age,
    SUM(CASE WHEN payment_method IS NULL THEN 1 ELSE 0 END ) AS null_payment
FROM customer_data;

-- ---------------------------------
-- Check Distinct Values in Text Columns
-- ---------------------------------

SELECT DISTINCT
    gender
FROM customer_data;

SELECT DISTINCT
    payment_method
FROM customer_data;

-- ---------------------------------
-- Check Age Range for invalid values
-- ---------------------------------

SELECT
    MIN(age) AS minimum_age,
    MAX(age) AS maximum_age,
    ROUND(avg(age),2) AS average_age
FROM customer_data;

SELECT
    COUNT(*) AS invalid_ages
FROM customer_data
WHERE age < 0 OR age > 100;

-- ---------------------------------
-- Check NULL percentage in age column
-- ---------------------------------

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END ) AS null_age,
    ROUND(SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS null_percentage
FROM customer_data;


-- ---------------------------------
-- Check Duplicates in Customer_ID
-- ---------------------------------

SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM customer_data
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- ---------------------------------
-- Check Whitespace and Empty Strings
-- ---------------------------------

SELECT
    COUNT(*) AS has_whitespaces
FROM customer_data
WHERE customer_id   != TRIM(customer_id)
OR gender           != TRIM(gender)
OR payment_method   != TRIM(payment_method);

SELECT
    COUNT(*) AS empty_strings
FROM customer_data
WHERE customer_id = ''
OR gender = ''
OR payment_method = '';

-- ============================================================
-- SECTION 3 — CLEANING: customer_data
-- ============================================================

-- ISSUE       : AGE COLUMN HAS 119 NULL VALUES (0.12% OF TOTAL AGE ROWS)
-- REASON      : NULL AGE VALUES CANNOT BE USED IN CUSTOMER SEGMENTATION OR DEMOGRAPHIC ANALYSIS QUERIES.
-- DECISION    : IMPUTING WITH COLUMN AVERAGE (43 YEARS) SINCE 0.12% IS WELL BELOW THE 5% THRESHOLD, SAFE TO IMPUTE
-- IMPACT      : ALL 99,457 ROWS PRESERVED, NO DATA LOSS

UPDATE customer_data
SET age = (
    SELECT ROUND(AVG(age))
    FROM (
        SELECT age
        FROM customer_data
        WHERE age IS NOT NULL
         ) AS temp
    )
WHERE age IS NULL;

-- ---------------------------------
-- Verify Cleaning
-- ---------------------------------

DESCRIBE customer_data;

SELECT
    COUNT(*) AS total_rows
FROM customer_data;

SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS null_customer,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END ) AS null_gender,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END ) AS null_age,
    SUM(CASE WHEN payment_method IS NULL THEN 1 ELSE 0 END ) AS null_payment
FROM customer_data;


-- ============================================================
-- SECTION 4 — EXPLORATION: sales_data
-- ============================================================

-- ---------------------------------
-- Preview Data
-- ---------------------------------

SELECT *
FROM sales_data
LIMIT 10;

-- ---------------------------------
-- Check Structure
-- ---------------------------------

DESCRIBE sales_data;

-- ---------------------------------
-- Check Row Count
-- ---------------------------------

SELECT
    COUNT(*) AS total_rows
FROM sales_data;

-- ---------------------------------
-- Check Columns Count
-- ---------------------------------

SELECT COUNT(*) AS total_columns
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'customers_order'
AND TABLE_NAME = 'sales_data';

-- ---------------------------------
-- Check NULL Values
-- ---------------------------------

SELECT
    SUM(CASE WHEN invoice_no IS NULL THEN 1 ELSE 0 END ) AS null_invoice,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS null_customer_ID,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END ) AS null_category,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END ) AS null_quantity,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END ) AS null_price,
    SUM(CASE WHEN invoice_date IS NULL THEN 1 ELSE 0 END ) AS null_date,
    SUM(CASE WHEN shopping_mall IS NULL THEN 1 ELSE 0 END ) AS null_mall
FROM sales_data;

-- ---------------------------------
-- Check Distinct Values in Text Columns
-- ---------------------------------

SELECT
    category,
    COUNT(*) AS frequency,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),2) AS percentage
FROM sales_data
GROUP BY category
ORDER BY frequency DESC;

SELECT
    shopping_mall,
    COUNT(*) AS frequency,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),2) AS percentage
FROM sales_data
GROUP BY shopping_mall
ORDER BY frequency DESC;

-- ---------------------------------
-- Check Duplicates
-- ---------------------------------

SELECT
    invoice_no,
    COUNT(*) AS occurrences
FROM sales_data
GROUP BY invoice_no
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM sales_data
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

SELECT
    invoice_no,
    customer_id,
    COUNT(*) AS occurrences
FROM sales_data
GROUP BY invoice_no,
         customer_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- ---------------------------------
-- Check Quantity Column
-- ---------------------------------

SELECT
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity
FROM sales_data;

SELECT
    SUM(CASE WHEN quantity = 0 THEN 1 ELSE 0 END) AS zero_quantity,
    SUM(CASE WHEN quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity
FROM sales_data;

-- ---------------------------------
-- Check Price Column
-- ---------------------------------

SELECT
    SUM(CASE WHEN price = 0 THEN 1 ELSE 0 END ) AS zero_price,
    SUM(CASE WHEN price < 0 THEN 1 ELSE 0 END ) AS negative_price
FROM sales_data;

SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    ROUND(AVG(price),2) AS average_price
FROM sales_data;

-- ---------------------------------
-- Check Date Columns
-- ---------------------------------

SELECT
    invoice_date
FROM sales_data
LIMIT 20;

-- ---------------------------------
-- Check Whitespace and Empty Strings
-- ---------------------------------

SELECT
    COUNT(*) AS has_whitespace
FROM sales_data
WHERE invoice_no    != TRIM(invoice_no)
OR customer_id      != TRIM(customer_id)
OR category         != TRIM(category)
OR shopping_mall    != TRIM(shopping_mall);

SELECT
    COUNT(*) AS empty_strings
FROM sales_data
WHERE invoice_no = ''
OR customer_id = ''
OR category = ''
OR shopping_mall = '';


-- ============================================================
-- SECTION 5 — CLEANING: Sales_data
-- ============================================================

-- CLEAN 1: CONVERT INVOICE_DATE FROM TEXT TO DATE

-- ISSUE   : COLUMN IS STORED AS TEXT
-- REASON  : STORING DATES AS TEXT PREVENTS DATE FUNCTIONS LIKE DATEDIFF() , MONTH(), YEAR() FROM WORKING CORRECTLY IN ANALYSIS QUERIES.
-- DECISION: DIRECTLY MODIFIED INVOICE_DATE COLUMN FROM TEXT TO DATE
--           USING ALTER TABLE MODIFY SINCE DATAGRIP HAD ALREADY CONVERTED THE FORMAT TO YYYY-MM-DD DURING CSV IMPORT
-- IMPACT  : INVOICE_DATE IS NOW PROPER DATE TYPE, ALL DATA-BASED
--           ANALYSIS FUNCTIONS WILL NOW WORK CORRECTLY IN FUTURE PROJECTS

ALTER TABLE sales_data
MODIFY
    invoice_date DATE;

-- ---------------------------------
-- Verify Cleaning
-- ---------------------------------

SELECT
    SUM(CASE WHEN invoice_no IS NULL THEN 1 ELSE 0 END ) AS null_invoice,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS null_customer_ID,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END ) AS null_category,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END ) AS null_quantity,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END ) AS null_price,
    SUM(CASE WHEN invoice_date IS NULL THEN 1 ELSE 0 END ) AS null_date,
    SUM(CASE WHEN shopping_mall IS NULL THEN 1 ELSE 0 END ) AS null_mall
FROM sales_data;

DESCRIBE sales_data;

SELECT
    COUNT(*) AS total_rows
FROM sales_data;

SELECT
    MIN(invoice_date) AS minimum_date,
    MAX(invoice_date) AS maximum_date
FROM sales_data;

SELECT
    COUNT(*) AS future_dates
FROM sales_data
WHERE invoice_date > CURDATE();

-- ============================================================
-- SECTION 6 — CROSS TABLE VALIDATION
-- ============================================================

-- 1. VERIFYING RELATIONSHIP INTEGRITY BOTH TABLES
-- 2. EVERY CUSTOMER_ID IN SALES DATA MUST EXIST IN CUSTOMER DATA

SELECT
    COUNT(*) AS orphaned_sales
FROM sales_data AS s
LEFT JOIN customer_data AS c
    ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT
    COUNT(DISTINCT customer_id) AS unique_customers_in_customer_data
FROM customer_data;

SELECT
    COUNT(DISTINCT customer_id) AS unique_customers_in_sales_data
FROM sales_data;

-- ============================================================
-- SECTION 7 — FINAL SUMMARY
-- ============================================================

-- ---------------------------------
-- Final Row Counts
-- ---------------------------------

SELECT
    'customer_data' AS table_name,
    COUNT(*) AS total_rows
FROM customer_data
UNION ALL
SELECT
    'sales_data',
    COUNT(*) AS total_rows
FROM sales_data;

-- ---------------------------------
-- Final Structure
-- ---------------------------------

DESCRIBE customer_data;
DESCRIBE sales_data;

-- ---------------------------------
-- Final NULL Check for customer_data
-- ---------------------------------

SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS null_customer,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END ) AS null_gender,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END ) AS null_age,
    SUM(CASE WHEN payment_method IS NULL THEN 1 ELSE 0 END ) AS null_payment
FROM customer_data;

-- ---------------------------------
-- Final NULL Check for sales_data
-- ---------------------------------

SELECT
    SUM(CASE WHEN invoice_no IS NULL THEN 1 ELSE 0 END ) AS null_invoice,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS null_customer_ID,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END ) AS null_category,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END ) AS null_quantity,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END ) AS null_price,
    SUM(CASE WHEN invoice_date IS NULL THEN 1 ELSE 0 END ) AS null_date,
    SUM(CASE WHEN shopping_mall IS NULL THEN 1 ELSE 0 END ) AS null_mall
FROM sales_data;

-- ============================================================
-- CLEANING DECISIONS SUMMARY
-- ============================================================
--
-- table_name: Customer_data
--   1. FILLED 119 NULL AGE VALUES (0.12%) WITH COLUMN AVERAGE (43 YEARS) - BELOW 5% THRESHOLD, SAFE TO IMPUTE


-- table_name: Sales_data
--   1. CONVERTED INVOICE_DATE FROM TEXT TYPE TO DATE TYPE TO ENABLE ACCURATE DATE-BASED ANALYSIS IN FUTURE PROJECTS
-- ============================================================

