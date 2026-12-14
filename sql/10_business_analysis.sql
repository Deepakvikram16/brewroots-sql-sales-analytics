/* =============================================================================
   10_business_analysis.sql  -  18 business questions for BrewRoots
   -----------------------------------------------------------------------------
   Revenue definition (used everywhere):
       LineRevenue = Quantity * UnitPrice * (1 - DiscountPct/100)
       Only OrderStatus = 'Completed' counts. Cancelled and Pending are excluded.
   Gross profit = LineRevenue - (Quantity * Products.CostPrice)
   Most queries read from the views created in 03_views_and_indexes.sql.
   ============================================================================= */
USE BrewRootsDB;
GO

-- B1. Headline KPIs: revenue, orders, units, gross profit and margin
SELECT SUM(LineRevenue)                                   AS TotalRevenue,
       COUNT(DISTINCT OrderID)                            AS CompletedOrders,
       SUM(Quantity)                                      AS UnitsSold,
       SUM(LineProfit)                                    AS GrossProfit,
       CAST(100.0 * SUM(LineProfit) / SUM(LineRevenue) AS DECIMAL(5,2)) AS GrossMarginPct
FROM   dbo.vw_CompletedSales;

-- B2. Monthly sales trend with month-over-month growth %
SELECT MonthStart, Orders, Revenue,
       CAST(100.0 * (Revenue - LAG(Revenue) OVER (ORDER BY MonthStart))
            / NULLIF(LAG(Revenue) OVER (ORDER BY MonthStart), 0) AS DECIMAL(7,2)) AS MoMGrowthPct
FROM   dbo.vw_MonthlySales
ORDER BY MonthStart;

-- B3. Top 10 customers by revenue
SELECT TOP 10 CustomerName, City, LoyaltyTier, CompletedOrders, TotalRevenue
FROM   dbo.vw_CustomerSummary
ORDER BY TotalRevenue DESC, CustomerName;

-- B4. Best-selling products (by units, with revenue)
SELECT TOP 10 ProductName, Category, SUM(Quantity) AS UnitsSold, SUM(LineRevenue) AS Revenue
FROM   dbo.vw_CompletedSales
GROUP BY ProductName, Category
ORDER BY UnitsSold DESC, Revenue DESC;

-- B5. Revenue and profit by category with share of total
SELECT Category,
       SUM(LineRevenue) AS Revenue,
       SUM(LineProfit)  AS GrossProfit,
       CAST(100.0 * SUM(LineRevenue) / SUM(SUM(LineRevenue)) OVER () AS DECIMAL(5,2)) AS PctOfRevenue
FROM   dbo.vw_CompletedSales
GROUP BY Category
ORDER BY Revenue DESC;

-- B6. City-wise sales
SELECT City, COUNT(DISTINCT CustomerID) AS ActiveCustomers,
       COUNT(DISTINCT OrderID) AS Orders, SUM(LineRevenue) AS Revenue
FROM   dbo.vw_CompletedSales
GROUP BY City
ORDER BY Revenue DESC;

-- B7. Average order value (AOV): overall and by payment method
SELECT 'All orders' AS Segment, CAST(SUM(LineRevenue) / COUNT(DISTINCT OrderID) AS DECIMAL(10,2)) AS AOV
FROM   dbo.vw_CompletedSales
UNION ALL
SELECT PaymentMethod, CAST(SUM(LineRevenue) / COUNT(DISTINCT OrderID) AS DECIMAL(10,2))
FROM   dbo.vw_CompletedSales
GROUP BY PaymentMethod
ORDER BY AOV DESC;

-- B8. Customers with no orders at all (re-engagement list)
SELECT c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName, c.City, c.JoinDate, c.LoyaltyTier
FROM   dbo.Customers c
LEFT JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
WHERE  o.OrderID IS NULL
ORDER BY c.CustomerID;

-- B9. Products with no completed sale (dead stock candidates). Includes products that
--     were ordered only in Cancelled or Pending orders.
SELECT p.ProductID, p.ProductName, p.Category, p.StockQty,
       CAST(p.StockQty * p.CostPrice AS DECIMAL(12,2)) AS StockValueAtCost
FROM   dbo.Products p
WHERE  NOT EXISTS (SELECT 1 FROM dbo.vw_CompletedSales s WHERE s.ProductID = p.ProductID)
ORDER BY StockValueAtCost DESC;

-- B10. Top 3 customers per city by revenue
WITH CityRank AS (
    SELECT City, CustomerName, SUM(LineRevenue) AS Revenue,
           ROW_NUMBER() OVER (PARTITION BY City ORDER BY SUM(LineRevenue) DESC, CustomerName) AS CityRankNo
    FROM   dbo.vw_CompletedSales
    GROUP BY City, CustomerID, CustomerName
)
SELECT City, CityRankNo, CustomerName, Revenue
FROM   CityRank
WHERE  CityRankNo <= 3
ORDER BY City, CityRankNo;

-- B11. Repeat purchase rate: one-time vs repeat customers (completed orders)
WITH OrdersPerCustomer AS (
    SELECT CustomerID, COUNT(DISTINCT OrderID) AS Orders
    FROM   dbo.vw_CompletedSales
    GROUP BY CustomerID
)
SELECT SUM(CASE WHEN Orders = 1 THEN 1 ELSE 0 END)  AS OneTimeCustomers,
       SUM(CASE WHEN Orders >= 2 THEN 1 ELSE 0 END) AS RepeatCustomers,
       COUNT(*)                                     AS BuyingCustomers,
       CAST(100.0 * SUM(CASE WHEN Orders >= 2 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS RepeatRatePct
FROM   OrdersPerCustomer;

-- B12. Cancellation rate by payment method (all orders)
SELECT PaymentMethod,
       COUNT(*) AS TotalOrders,
       SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledOrders,
       CAST(100.0 * SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS CancelRatePct
FROM   dbo.Orders
GROUP BY PaymentMethod
ORDER BY CancelRatePct DESC, PaymentMethod;

-- B13. Loyalty tier contribution to revenue
SELECT LoyaltyTier,
       COUNT(DISTINCT CustomerID) AS BuyingCustomers,
       SUM(LineRevenue)           AS Revenue,
       CAST(SUM(LineRevenue) / COUNT(DISTINCT CustomerID) AS DECIMAL(10,2)) AS RevenuePerCustomer
FROM   dbo.vw_CompletedSales
GROUP BY LoyaltyTier
ORDER BY Revenue DESC;

-- B14. Subscribers vs non-subscribers: orders per customer and average order value
SELECT CASE WHEN IsSubscriber = 1 THEN 'Subscriber' ELSE 'Non-subscriber' END AS Segment,
       COUNT(DISTINCT CustomerID) AS BuyingCustomers,
       COUNT(DISTINCT OrderID)    AS Orders,
       CAST(1.0 * COUNT(DISTINCT OrderID) / COUNT(DISTINCT CustomerID) AS DECIMAL(5,2)) AS OrdersPerCustomer,
       CAST(SUM(LineRevenue) / COUNT(DISTINCT OrderID) AS DECIMAL(10,2)) AS AOV
FROM   dbo.vw_CompletedSales
GROUP BY IsSubscriber
ORDER BY Segment;

-- B15. Customer segmentation (RFM-lite): recency in days vs latest order in the data, and spend
--      Reference date = latest order date in the dataset, so results do not change over time.
WITH Ref AS (SELECT MAX(OrderDate) AS RefDate FROM dbo.Orders),
CustomerMetrics AS (
    SELECT CustomerID, CustomerName, CompletedOrders, TotalRevenue,
           DATEDIFF(DAY, LastOrderDate, (SELECT RefDate FROM Ref)) AS DaysSinceLastOrder
    FROM   dbo.vw_CustomerSummary
    WHERE  CompletedOrders > 0
)
SELECT CustomerName, CompletedOrders, TotalRevenue, DaysSinceLastOrder,
       CASE WHEN CompletedOrders >= 2 AND DaysSinceLastOrder <= 90  THEN 'Champion'
            WHEN CompletedOrders >= 2                              THEN 'Loyal - at risk'
            WHEN DaysSinceLastOrder <= 90                          THEN 'New / Promising'
            ELSE 'Lapsed one-time buyer'
       END AS Segment
FROM   CustomerMetrics
ORDER BY TotalRevenue DESC, CustomerName;

-- B16. Average days between consecutive orders for repeat customers (LAG)
WITH CustomerOrders AS (
    SELECT DISTINCT CustomerID, CustomerName, OrderID, OrderDate FROM dbo.vw_CompletedSales
),
Gaps AS (
    SELECT CustomerName, OrderDate,
           DATEDIFF(DAY, LAG(OrderDate) OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID), OrderDate) AS DaysBetween
    FROM   CustomerOrders
)
SELECT CustomerName, COUNT(DaysBetween) AS Repeats, CAST(AVG(1.0 * DaysBetween) AS DECIMAL(7,1)) AS AvgDaysBetweenOrders
FROM   Gaps
WHERE  DaysBetween IS NOT NULL
GROUP BY CustomerName
ORDER BY AvgDaysBetweenOrders, CustomerName;

-- B17. Market basket: product pairs most often bought together in the same completed order
SELECT TOP 10 p1.ProductName AS ProductA, p2.ProductName AS ProductB, COUNT(*) AS TimesTogether
FROM   dbo.vw_CompletedSales a
JOIN   dbo.vw_CompletedSales b ON a.OrderID = b.OrderID AND a.ProductID < b.ProductID
JOIN   dbo.Products p1 ON p1.ProductID = a.ProductID
JOIN   dbo.Products p2 ON p2.ProductID = b.ProductID
GROUP BY p1.ProductName, p2.ProductName
ORDER BY TimesTogether DESC, ProductA, ProductB;

-- B18. Discount impact: revenue and margin by discount band
SELECT CASE WHEN DiscountPct = 0  THEN '0%  (no discount)'
            WHEN DiscountPct <= 5 THEN '1-5%'
            ELSE '6-15%'
       END AS DiscountBand,
       COUNT(*)         AS OrderLines,
       SUM(Quantity)    AS UnitsSold,
       SUM(LineRevenue) AS Revenue,
       CAST(100.0 * SUM(LineProfit) / SUM(LineRevenue) AS DECIMAL(5,2)) AS GrossMarginPct
FROM   dbo.vw_CompletedSales
GROUP BY CASE WHEN DiscountPct = 0  THEN '0%  (no discount)'
              WHEN DiscountPct <= 5 THEN '1-5%'
              ELSE '6-15%' END
ORDER BY MIN(DiscountPct);

-- B19. Restock alert: fast sellers with low remaining stock
SELECT TOP 10 p.ProductName, p.StockQty, SUM(s.Quantity) AS UnitsSold
FROM   dbo.Products p
JOIN   dbo.vw_CompletedSales s ON s.ProductID = p.ProductID
GROUP BY p.ProductName, p.StockQty
HAVING p.StockQty < 30
ORDER BY UnitsSold DESC, p.ProductName;
GO
