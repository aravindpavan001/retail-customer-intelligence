-- 1. CREATE DATABASE
CREATE DATABASE customer_analytics;
GO

USE customer_analytics;
GO


-- 2. CREATE TABLE
CREATE TABLE retail_data (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME,
    UnitPrice DECIMAL(10,2),
    CustomerID BIGINT,
    Country VARCHAR(50)
);


-- 3. CLEANING


-- Remove NULL customers
DELETE FROM retail_data
WHERE CustomerID IS NULL;

-- Remove cancellations
DELETE FROM retail_data
WHERE InvoiceNo LIKE 'C%';

-- Remove invalid values
DELETE FROM retail_data
WHERE Quantity <= 0 OR UnitPrice <= 0;


-- 4. ADD REVENUE COLUMN
ALTER TABLE retail_data
ADD Revenue DECIMAL(10,2);

UPDATE retail_data
SET Revenue = Quantity * UnitPrice;


-- 5. TOTAL REVENUE
SELECT SUM(Revenue) AS total_revenue
FROM retail_data;


-- 6. MONTHLY REVENUE TREND
SELECT 
    FORMAT(InvoiceDate, 'yyyy-MM') AS month,
    SUM(Revenue) AS revenue
FROM retail_data
GROUP BY FORMAT(InvoiceDate, 'yyyy-MM')
ORDER BY month;


-- 7. TOP 10 CUSTOMERS
SELECT TOP 10
    CustomerID,
    SUM(Revenue) AS total_revenue
FROM retail_data
GROUP BY CustomerID
ORDER BY total_revenue DESC;



-- 9. CUSTOMER SEGMENTATION
SELECT 
    CustomerID,
    SUM(Revenue) AS total_spend,
    CASE 
        WHEN SUM(Revenue) > 5000 THEN 'High Value'
        WHEN SUM(Revenue) > 2000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS segment
FROM retail_data
GROUP BY CustomerID;


-- 10. CHURN RISK
WITH max_date AS (
    SELECT MAX(InvoiceDate) AS max_dt FROM retail_data
)
SELECT 
    r.CustomerID,
    MAX(r.InvoiceDate) AS last_purchase,
    DATEDIFF(DAY, MAX(r.InvoiceDate), m.max_dt) AS days_inactive
FROM retail_data r
CROSS JOIN max_date m
GROUP BY r.CustomerID
HAVING DATEDIFF(DAY, MAX(r.InvoiceDate), m.max_dt) > 90;


-- 11. CUSTOMER RANKING
SELECT 
    CustomerID,
    SUM(Revenue) AS total_revenue,
    RANK() OVER (ORDER BY SUM(Revenue) DESC) AS rank
FROM retail_data
GROUP BY CustomerID;


-- 12. TOP 20% CONTRIBUTION
WITH customer_revenue AS (
    SELECT 
        CustomerID,
        SUM(Revenue) AS revenue
    FROM retail_data
    GROUP BY CustomerID
)
SELECT 
    CustomerID,
    revenue,
    NTILE(5) OVER (ORDER BY revenue DESC) AS segment
FROM customer_revenue;