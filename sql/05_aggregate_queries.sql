/* =============================================================================
   05_aggregate_queries.sql  -  COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
   Revenue = Quantity * UnitPrice * (1 - DiscountPct/100), Completed orders only.
   ============================================================================= */
USE BrewRootsDB;
GO

-- A1. Row counts of every table (data sanity check)
SELECT 'Customers' AS TableName, COUNT(*) AS RowCnt FROM dbo.Customers
UNION ALL SELECT 'Products',     COUNT(*) FROM dbo.Products
UNION ALL SELECT 'Orders',       COUNT(*) FROM dbo.Orders
UNION ALL SELECT 'OrderDetails', COUNT(*) FROM dbo.OrderDetails;

-- A2. Orders by status
SELECT OrderStatus, COUNT(*) AS Orders
FROM   dbo.Orders
GROUP BY OrderStatus
ORDER BY Orders DESC;

-- A3. Product price statistics per category
SELECT Category,
       COUNT(*)                        AS Products,
       MIN(UnitPrice)                  AS MinPrice,
       MAX(UnitPrice)                  AS MaxPrice,
       CAST(AVG(UnitPrice) AS DECIMAL(10,2)) AS AvgPrice
FROM   dbo.Products
GROUP BY Category
ORDER BY AvgPrice DESC;

-- A4. Customers per city (GROUP BY) and which cities have more than 3 (HAVING)
SELECT City, COUNT(*) AS Customers
FROM   dbo.Customers
GROUP BY City
HAVING COUNT(*) > 3
ORDER BY City;

-- A5. Completed revenue by payment method
SELECT PaymentMethod,
       COUNT(DISTINCT OrderID) AS Orders,
       SUM(LineRevenue)        AS Revenue
FROM   dbo.vw_CompletedSales
GROUP BY PaymentMethod
ORDER BY Revenue DESC;

-- A6. Products that sold more than 5 units in completed orders (HAVING on an aggregate)
SELECT ProductName, SUM(Quantity) AS UnitsSold, SUM(LineRevenue) AS Revenue
FROM   dbo.vw_CompletedSales
GROUP BY ProductName
HAVING SUM(Quantity) > 5
ORDER BY UnitsSold DESC, ProductName;

-- A7. Largest and smallest completed order value
SELECT MIN(OrderValue) AS SmallestOrder,
       MAX(OrderValue) AS LargestOrder,
       CAST(AVG(OrderValue) AS DECIMAL(10,2)) AS AvgOrder
FROM  (SELECT OrderID, SUM(LineRevenue) AS OrderValue
       FROM dbo.vw_CompletedSales
       GROUP BY OrderID) AS x;
GO
