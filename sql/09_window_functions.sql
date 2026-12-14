/* =============================================================================
   09_window_functions.sql
   ROW_NUMBER, RANK, DENSE_RANK, PARTITION BY, running totals, LAG, NTILE, moving average
   ============================================================================= */
USE BrewRootsDB;
GO

-- W1. ROW_NUMBER / RANK / DENSE_RANK side by side: products ranked by units sold.
--     Ties get the same RANK/DENSE_RANK but different ROW_NUMBERs.
WITH ProductUnits AS (
    SELECT ProductName, SUM(Quantity) AS UnitsSold
    FROM   dbo.vw_CompletedSales
    GROUP BY ProductName
)
SELECT ProductName, UnitsSold,
       ROW_NUMBER() OVER (ORDER BY UnitsSold DESC, ProductName) AS RowNum,
       RANK()       OVER (ORDER BY UnitsSold DESC)              AS RankNum,
       DENSE_RANK() OVER (ORDER BY UnitsSold DESC)              AS DenseRankNum
FROM   ProductUnits
ORDER BY UnitsSold DESC, ProductName;

-- W2. PARTITION BY: best-selling product in each category by revenue
WITH CategoryProduct AS (
    SELECT Category, ProductName, SUM(LineRevenue) AS Revenue
    FROM   dbo.vw_CompletedSales
    GROUP BY Category, ProductName
),
Ranked AS (
    SELECT Category, ProductName, Revenue,
           RANK() OVER (PARTITION BY Category ORDER BY Revenue DESC) AS RankInCategory
    FROM   CategoryProduct
)
SELECT Category, ProductName, Revenue
FROM   Ranked
WHERE  RankInCategory = 1
ORDER BY Category;

-- W3. Running total of monthly revenue (explicit ROWS frame)
SELECT MonthStart, Revenue,
       SUM(Revenue) OVER (ORDER BY MonthStart ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningRevenue
FROM   dbo.vw_MonthlySales
ORDER BY MonthStart;

-- W4. LAG: month-over-month revenue change
--     (LAG compares with the previous month that HAS sales; August has none, so
--      September is compared with July.)
SELECT MonthStart, Revenue,
       LAG(Revenue) OVER (ORDER BY MonthStart) AS PrevMonthRevenue,
       Revenue - LAG(Revenue) OVER (ORDER BY MonthStart) AS Change
FROM   dbo.vw_MonthlySales
ORDER BY MonthStart;

-- W5. 3-month moving average of revenue
SELECT MonthStart, Revenue,
       CAST(AVG(Revenue) OVER (ORDER BY MonthStart ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS DECIMAL(10,2)) AS MovingAvg3
FROM   dbo.vw_MonthlySales
ORDER BY MonthStart;

-- W6. NTILE: split customers into 4 spend quartiles (1 = highest spenders)
SELECT CustomerName, TotalRevenue,
       NTILE(4) OVER (ORDER BY TotalRevenue DESC) AS SpendQuartile
FROM   dbo.vw_CustomerSummary
WHERE  CompletedOrders > 0
ORDER BY TotalRevenue DESC, CustomerName;

-- W7. PARTITION BY with running total: each customer's cumulative spend over their orders
WITH CustomerOrders AS (
    SELECT CustomerID, CustomerName, OrderID, OrderDate, SUM(LineRevenue) AS OrderValue
    FROM   dbo.vw_CompletedSales
    GROUP BY CustomerID, CustomerName, OrderID, OrderDate
)
SELECT CustomerName, OrderID, OrderDate, OrderValue,
       SUM(OrderValue) OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID
                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS CumulativeSpend,
       ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID) AS OrderSequence
FROM   CustomerOrders
ORDER BY CustomerName, OrderDate, OrderID;
GO
