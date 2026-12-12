-- SUPERSTORE SALES ANALYSIS USING SQL (SQLite)
-- Table SampleSuperstore = raw CSV import (columns c1 to c21)

-- Setup: create a clean table with proper column names
CREATE TABLE orders AS
SELECT c2 AS order_id, c3 AS order_date, c4 AS ship_date,
       c8 AS segment, c11 AS state, c13 AS region,
       c15 AS category, c16 AS sub_category, c17 AS product_name,
       CAST(c18 AS REAL) AS sales,
       CAST(c19 AS INTEGER) AS quantity,
       CAST(c20 AS REAL) AS discount,
       CAST(c21 AS REAL) AS profit
FROM SampleSuperstore
WHERE c2 <> 'Order ID';

-- Cleaning: remove duplicate rows (9,993 rows remain)
DELETE FROM orders
WHERE rowid NOT IN (
  SELECT MIN(rowid) FROM orders
  GROUP BY order_id, order_date, ship_date, segment, state, region,
           category, sub_category, product_name,
           sales, quantity, discount, profit
);

-- Q1. Which region sells the most and earns the most?
-- Finding: West has the highest sales and profit.
SELECT region,
       ROUND(SUM(sales)) AS total_sales,
       ROUND(SUM(profit)) AS total_profit
FROM orders
GROUP BY region
ORDER BY total_sales DESC;

-- Q2. Which sub-categories lose money?
-- Finding: Tables, Bookcases and Supplies make a loss.
SELECT sub_category,
       ROUND(SUM(profit)) AS total_profit,
       ROUND(AVG(discount) * 100, 1) AS avg_discount_percent
FROM orders
GROUP BY sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit;

-- Q3. Which 10 products sell the most?
-- Finding: high sales do not always mean profit; the top 10 includes a loss.
SELECT product_name,
       ROUND(SUM(sales)) AS total_sales,
       ROUND(SUM(profit)) AS total_profit
FROM orders
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 10;

-- Q4. Is the business growing each year?
-- Finding: sales dipped slightly in 2015, then grew. Profit rose every year.
SELECT SUBSTR(order_date, -4) AS order_year,
       ROUND(SUM(sales)) AS total_sales,
       ROUND(SUM(profit)) AS total_profit
FROM orders
GROUP BY order_year
ORDER BY order_year;

-- Q5. Which states lose the most money?
-- Finding: Texas, Ohio and Pennsylvania have the biggest losses.
SELECT state,
       ROUND(SUM(sales)) AS total_sales,
       ROUND(SUM(profit)) AS total_profit
FROM orders
GROUP BY state
HAVING SUM(profit) < 0
ORDER BY total_profit
LIMIT 5;

-- Q6. Do bigger discounts go with lower profit?
-- Finding: rows with discounts above 20% lost about $135,000;
-- rows with no discount earned about $321,000.
SELECT CASE
         WHEN discount = 0 THEN '1. No discount'
         WHEN discount <= 0.2 THEN '2. Up to 20%'
         ELSE '3. Above 20%'
       END AS discount_group,
       COUNT(*) AS number_of_rows,
       ROUND(SUM(sales)) AS total_sales,
       ROUND(SUM(profit)) AS total_profit
FROM orders
GROUP BY discount_group
ORDER BY discount_group;
