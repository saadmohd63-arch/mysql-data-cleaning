# 🛍️ Istanbul Shopping Mall — Data Cleaning Project

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)
![Tool](https://img.shields.io/badge/Tool-DataGrip-black?logo=jetbrains)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

-----

## 📌 Project Overview

This project performs end-to-end data cleaning on a retail sales dataset
containing customer demographics and transaction records from 10 shopping
malls in Istanbul, Turkey.

The goal is to prepare raw, uncleaned data for accurate analysis by
identifying and resolving data quality issues across both tables.
Every cleaning decision is fully documented with reasoning to ensure
transparency and reproducibility.

-----

## 📂 Dataset

|Detail        |Info                                                                    |
|--------------|------------------------------------------------------------------------|
| **Source** | [Kaggle — Sales and Customer Data](https://www.kaggle.com/datasets/dataceo/sales-and-customer-data?select=customer_data.csv) |
|**Tables**    |2 (customer_data, sales_data)                                           |
|**Total Rows** |99,457 rows per table                                                   |
|**Time Period**|2021 — 2023                                                             |
|**Location**  |Istanbul, Turkey                                                        |

-----

## 🗂️ Database Schema

### `customer_data`

|Column        |Data Type|Description                                          |
|--------------|---------|-----------------------------------------------------|
|customer_id   |VARCHAR  |Unique customer identifier                           |
|gender        |VARCHAR  |Customer gender (Male / Female)                      |
|age           |INT      |Customer age                                         |
|payment_method|VARCHAR  |Payment method used (Cash / Credit Card / Debit Card)|

### `sales_data`

|Column       |Data Type|Description                         |
|-------------|---------|------------------------------------|
|invoice_no   |VARCHAR  |Unique transaction identifier       |
|customer_id  |VARCHAR  |Foreign key linking to customer_data|
|category     |VARCHAR  |Product category (8 categories)     |
|quantity     |INT      |Number of items purchased           |
|price        |DECIMAL  |Price per item in Turkish Lira      |
|invoice_date |DATE     |Date of transaction                 |
|shopping_mall|VARCHAR  |Shopping mall name (10 malls)       |

-----

## 🔧 Tools Used

- **MySQL 8.0** — Database and SQL queries
- **DataGrip** — IDE for writing and executing SQL
- **GitHub** — Version control and portfolio hosting

-----

## 🔍 Data Quality Issues Found

### `customer_data`

|Issue           |Column          |Details                        |
|----------------|----------------|-------------------------------|
|NULL values     |`age`           |119 NULL values (0.12% of rows)|
|No duplicates   |`customer_id`   |All 99,457 IDs are unique ✅    |
|No whitespace   |All text columns|Clean ✅                        |
|No empty strings|All text columns|Clean ✅                        |
|Valid age range |`age`           |Min: 18, Max: 69, Avg: 43 ✅    |

### `sales_data`

|Issue             |Column          |Details                         |
|------------------|----------------|--------------------------------|
|Wrong data type   |`invoice_date`  |Stored as TEXT instead of DATE  |
|No NULL values    |All columns     |Fully populated ✅               |
|No duplicates     |`invoice_no`    |All 99,457 invoices are unique ✅|
|No zero prices    |`price`         |Min: 5.23, Max: 5,250 ✅         |
|No zero quantities|`quantity`      |Min: 1, Max: 5 ✅                |
|No whitespace     |All text columns|Clean ✅                         |
|No empty strings  |All text columns|Clean ✅                         |
|No future dates   |`invoice_date`  |All dates within 2021–2023 ✅    |

-----

## 🧹 Cleaning Decisions Made

### `customer_data`

**1. NULL Age Values → Filled with Column Average**

- **Issue:** 119 rows had NULL in the `age` column
- **Reason:** NULL age values cannot be used in customer segmentation
  or demographic analysis queries
- **Decision:** Imputed with column average (43 years) since 0.12% is
  well below the 5% threshold — safe to impute without introducing bias
- **Impact:** All 99,457 rows preserved, zero data loss

```sql
UPDATE customer_data
SET age = (
    SELECT ROUND(AVG(age))
    FROM (
        SELECT age FROM customer_data
        WHERE age IS NOT NULL
    ) AS temp
)
WHERE age IS NULL;
```

-----

### `sales_data`

**1. invoice_date Data Type → Converted from TEXT to DATE**

- **Issue:** `invoice_date` column was stored as TEXT
- **Reason:** Storing dates as TEXT prevents date functions like
  `DATEDIFF()`, `MONTH()`, `YEAR()` from working correctly in
  analysis queries
- **Decision:** Directly modified the column from TEXT to DATE using
  `ALTER TABLE MODIFY` since DataGrip had already converted the format
  to YYYY-MM-DD during CSV import — no format conversion required
- **Impact:** `invoice_date` is now proper DATE type, enabling all
  date-based analysis functions in future projects

```sql
ALTER TABLE sales_data
MODIFY invoice_date DATE;
```

-----

## ✅ Cross Table Validation

Every `customer_id` in `sales_data` was verified to exist in
`customer_data` — zero orphaned records found, confirming full
referential integrity between both tables.

-----

## 📊 Final Row Counts

|Table        |Rows Before|Rows After|Change         |
|-------------|-----------|----------|---------------|
|customer_data|99,457     |99,457    |No rows removed|
|sales_data   |99,457     |99,457    |No rows removed|

-----

## ▶️ How to Run This Project

**Prerequisites:**

- MySQL 8.0 or higher installed
- DataGrip or MySQL Workbench
- Dataset CSV files downloaded from Kaggle

**Steps:**

1. Download `customer_data.csv` and `sales_data.csv` from Kaggle
1. Open DataGrip and connect to your local MySQL instance
1. Import both CSV files into a new schema:
- Right click schema → Import Data from File
- ✅ Tick **First row is header**
- Set encoding to **UTF-8**
1. Open `data_cleaning_project.sql`
1. Run each section in order from Section 1 to Section 7

-----

## 💡 Key Learnings

- Always explore data before touching it — understand what you’re
  working with before writing a single cleaning query
- NULL values require context — 0.12% NULLs in age is safely imputed
  with average, but a higher percentage would require a different strategy
- Date columns stored as TEXT are a common import issue — always check
  data types immediately after importing CSV files
- Cross table validation is essential — verifying foreign key integrity
  prevents broken JOINs in all future analysis queries
- Every cleaning decision should be documented with reasoning, not just
  executed — this is what separates analytical thinking from just
  running queries

-----

## 📁 Repository Structure

```
mysql-data-cleaning/
│
├── 📄 README.md
└── 📄 data_cleaning_project.sql
```

-----

## 🔗 Connect With Me

- **GitHub:** [github.com/yourusername](https://github.com/saadmohd63-arch)
- **LinkedIn:** [linkedin.com/in/yourusername](https://linkedin.com/in/mohammad-saad-aqeel-0a8b81116)

-----

*This is Project 1 of a 5-part MySQL portfolio series built on the
Istanbul Shopping Mall dataset.*
