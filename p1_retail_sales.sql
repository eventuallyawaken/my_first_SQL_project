/* =========================================================
   PROJECT: Retail Sales Analysis
   DATABASE: p1_retail_db
   ========================================================= */


/* =========================
   1. DATABASE SETUP
   ========================= */

CREATE DATABASE IF NOT EXISTS p1_retail_db;
USE p1_retail_db;

/* 
Assumption: Table `retail_sales` already exists 
and contains raw imported data.
*/


/* =========================
   2. ADD A ROW NUMBER (PRIMARY KEY)
   ========================= */

ALTER TABLE retail_sales
ADD COLUMN row_number INT AUTO_INCREMENT PRIMARY KEY FIRST;


/* =========================
   3. BASIC DATA EXPLORATION
   ========================= */

-- Total rows
SELECT COUNT(*) AS total_rows FROM retail_sales;

-- Total columns
SELECT COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_name = 'retail_sales';

-- Total cells in dataset
SELECT 
    (SELECT COUNT(*) FROM retail_sales) *
    (SELECT COUNT(*) FROM information_schema.columns WHERE table_name='retail_sales')
    AS total_cells;

-- Unique customers
SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales;

-- Unique categories
SELECT DISTINCT category FROM retail_sales;


/* =========================
   4. NULL VALUE CHECK & CLEANING
   ========================= */

-- Find rows with any NULLs
SELECT *
FROM retail_sales
WHERE transactions_id IS NULL 
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR quantiy IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- Disable safe mode
SET sql_safe_updates = 0;

-- Delete dirty rows
DELETE FROM retail_sales
WHERE transactions_id IS NULL 
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR quantiy IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;


/* =========================
   5. FIX SALE_DATE FORMAT
   (Some rows have / some have -)
   ========================= */

UPDATE retail_sales
SET sale_date = CASE 
    WHEN sale_date LIKE '%/%' THEN STR_TO_DATE(sale_date, '%m/%d/%Y')
    WHEN sale_date LIKE '%-%' THEN STR_TO_DATE(sale_date, '%Y-%m-%d')
    ELSE NULL
END;

-- Convert column type to DATE
ALTER TABLE retail_sales
MODIFY COLUMN sale_date DATE;


/* =========================
   6. BASIC FILTER QUERIES
   ========================= */

-- Sales on specific date
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';

-- Clothing category, quantity >=4, November 2022
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantiy >= 4
  AND YEAR(sale_date) = 2022
  AND MONTH(sale_date) = 11;


/* =========================
   7. SALES AGGREGATIONS
   ========================= */

-- Total sales by category
SELECT 
    category, 
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY category;

-- Total orders and net sales by category
SELECT 
    category,
    SUM(total_sale) AS net_sale,
    COUNT(*) AS total_orders
FROM retail_sales
GROUP BY category;


/* =========================
   8. CUSTOMER ANALYSIS
   ========================= */

-- Average age of customers who bought Beauty products
SELECT ROUND(AVG(age)) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';

-- Transactions where total_sale > 1000
SELECT *
FROM retail_sales
WHERE total_sale > 1000;

-- Count of male customers
SELECT COUNT(*) AS male_count
FROM retail_sales
WHERE gender = 'Male';


/* =========================
   9. MONTHLY SALES ANALYSIS
   ========================= */

-- Average sale per month
SELECT 
    YEAR(sale_date) AS year_,
    MONTH(sale_date) AS month_,
    AVG(total_sale) AS avg_monthly_sale
FROM retail_sales
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY year_, month_;


/* =========================
   10. TOP 5 CUSTOMERS BY TOTAL SPENDING
   ========================= */

SELECT 
    customer_id,
    SUM(total_sale) AS total_spent
FROM retail_sales
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;


/* =========================
   11. UNIQUE CUSTOMERS PER CATEGORY
   ========================= */

SELECT 
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category;


/* =========================
   12. SHIFT ANALYSIS (Morning / Afternoon / Evening)
   ========================= */

WITH hourly_sales AS (
    SELECT *,
        CASE
            WHEN TIME(sale_time) BETWEEN '00:00:00' AND '11:59:59' THEN 'Morning'
            WHEN TIME(sale_time) BETWEEN '12:00:00' AND '17:59:59' THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT 
    shift,
    SUM(quantiy) AS total_quantity
FROM hourly_sales
GROUP BY shift;


/* =========================
   END OF PROJECT SCRIPT
   ========================= */
