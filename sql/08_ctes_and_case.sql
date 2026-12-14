/* =============================================================================
   08_ctes_and_case.sql  -  Common Table Expressions (incl. recursive) and CASE
   ============================================================================= */
USE BrewRootsDB;
GO

-- C1. Simple CTE: customer spend, then label customers with CASE
WITH CustomerSpend AS (
    SELECT CustomerID, CustomerName, SUM(LineRevenue) AS TotalSpend
    FROM   dbo.vw_CompletedSales
    GROUP BY CustomerID, CustomerName
)
SELECT CustomerName, TotalSpend,
       CASE WHEN TotalSpend >= 5000 THEN 'High Value'
            WHEN TotalSpend >= 2000 THEN 'Mid Value'
            ELSE 'Low Value'
       END AS SpendBand
FROM   CustomerSpend
ORDER BY TotalSpend DESC;

-- C2. Multiple CTEs: category revenue and its share of total revenue
WITH CategoryRevenue AS (
    SELECT Category, SUM(LineRevenue) AS Revenue
    FROM   dbo.vw_CompletedSales
    GROUP BY Category
),
TotalRevenue AS (
    SELECT SUM(Revenue) AS Total FROM CategoryRevenue
)
SELECT cr.Category, cr.Revenue,
       CAST(100.0 * cr.Revenue / tr.Total AS DECIMAL(5,2)) AS PctOfTotal
FROM   CategoryRevenue cr
CROSS JOIN TotalRevenue tr
ORDER BY cr.Revenue DESC;

-- C3. CASE in aggregation (conditional counts): order outcome mix per payment method
SELECT PaymentMethod,
       COUNT(*)                                             AS TotalOrders,
       SUM(CASE WHEN OrderStatus = 'Completed' THEN 1 ELSE 0 END) AS Completed,
       SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
       SUM(CASE WHEN OrderStatus = 'Pending'   THEN 1 ELSE 0 END) AS Pending
FROM   dbo.Orders
GROUP BY PaymentMethod
ORDER BY TotalOrders DESC;

-- C4. CASE to bucket products by price tier
SELECT ProductName, UnitPrice,
       CASE WHEN UnitPrice < 250  THEN 'Budget'
            WHEN UnitPrice < 600  THEN 'Standard'
            ELSE 'Premium'
       END AS PriceTier
FROM   dbo.Products
ORDER BY UnitPrice;

-- C5. Recursive CTE: a calendar of every month in 2026 joined to sales,
--     so months with zero sales (e.g. August) still appear in the report.
WITH Months AS (
    SELECT CAST('2026-01-01' AS DATE) AS MonthStart
    UNION ALL
    SELECT DATEADD(MONTH, 1, MonthStart) FROM Months WHERE MonthStart < '2026-12-01'
)
SELECT m.MonthStart,
       ISNULL(ms.Orders, 0)  AS Orders,
       ISNULL(ms.Revenue, 0) AS Revenue
FROM   Months m
LEFT JOIN dbo.vw_MonthlySales ms ON ms.MonthStart = m.MonthStart
ORDER BY m.MonthStart;
GO
