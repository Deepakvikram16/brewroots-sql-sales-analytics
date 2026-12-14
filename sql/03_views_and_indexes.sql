/* =============================================================================
   03_views_and_indexes.sql
   Project : BrewRoots - Retail Sales and Customer Analytics (SQL Server / T-SQL)
   Purpose : Reusable views (single source of truth for revenue) and indexes.
   Run order: after 02_insert_sample_data.sql, BEFORE the query scripts
              (the business analysis script uses these views).
   ============================================================================= */
USE BrewRootsDB;
GO

/* ---------- VIEWS ---------- */

-- Every order line (any status) with its calculated revenue and cost.
CREATE OR ALTER VIEW dbo.vw_OrderLines AS
SELECT  od.OrderDetailID,
        o.OrderID,
        o.CustomerID,
        o.OrderDate,
        o.OrderStatus,
        o.PaymentMethod,
        od.ProductID,
        od.Quantity,
        od.UnitPrice,
        od.DiscountPct,
        CAST(od.Quantity * od.UnitPrice * (1 - od.DiscountPct / 100.0) AS DECIMAL(12,2)) AS LineRevenue,
        CAST(od.Quantity * p.CostPrice AS DECIMAL(12,2))                                 AS LineCost
FROM    dbo.OrderDetails od
JOIN    dbo.Orders   o ON o.OrderID   = od.OrderID
JOIN    dbo.Products p ON p.ProductID = od.ProductID;
GO

-- Completed sales only, enriched with customer and product attributes.
-- Use this view for ALL revenue reporting.
CREATE OR ALTER VIEW dbo.vw_CompletedSales AS
SELECT  l.OrderDetailID, l.OrderID, l.OrderDate, l.PaymentMethod,
        c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName,
        c.City, c.State, c.LoyaltyTier, c.IsSubscriber,
        p.ProductID, p.ProductName, p.Category,
        l.Quantity, l.UnitPrice, l.DiscountPct,
        l.LineRevenue, l.LineCost,
        l.LineRevenue - l.LineCost AS LineProfit
FROM    dbo.vw_OrderLines l
JOIN    dbo.Customers c ON c.CustomerID = l.CustomerID
JOIN    dbo.Products p ON p.ProductID   = l.ProductID
WHERE   l.OrderStatus = 'Completed';
GO

-- One row per customer (including customers with no completed orders).
CREATE OR ALTER VIEW dbo.vw_CustomerSummary AS
SELECT  c.CustomerID,
        c.FirstName + ' ' + c.LastName AS CustomerName,
        c.City, c.LoyaltyTier, c.IsSubscriber,
        COUNT(DISTINCT s.OrderID)       AS CompletedOrders,
        ISNULL(SUM(s.LineRevenue), 0)   AS TotalRevenue,
        MAX(s.OrderDate)                AS LastOrderDate
FROM    dbo.Customers c
LEFT JOIN dbo.vw_CompletedSales s ON s.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName, c.City, c.LoyaltyTier, c.IsSubscriber;
GO

-- Monthly completed-sales summary.
CREATE OR ALTER VIEW dbo.vw_MonthlySales AS
SELECT  DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MonthStart,
        COUNT(DISTINCT OrderID)   AS Orders,
        SUM(Quantity)             AS UnitsSold,
        SUM(LineRevenue)          AS Revenue,
        SUM(LineProfit)           AS GrossProfit
FROM    dbo.vw_CompletedSales
GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1);
GO

/* ---------- INDEXES ----------
   PKs and UNIQUE constraints already create indexes (incl. OrderDetails(OrderID, ProductID)).
   The indexes below support the most common join / filter / group patterns. */

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Orders_CustomerID_OrderDate' AND object_id = OBJECT_ID(N'dbo.Orders'))
    CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_OrderDate
        ON dbo.Orders (CustomerID, OrderDate) INCLUDE (OrderStatus);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Orders_OrderDate' AND object_id = OBJECT_ID(N'dbo.Orders'))
    CREATE NONCLUSTERED INDEX IX_Orders_OrderDate
        ON dbo.Orders (OrderDate) INCLUDE (OrderStatus, PaymentMethod);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OrderDetails_ProductID' AND object_id = OBJECT_ID(N'dbo.OrderDetails'))
    CREATE NONCLUSTERED INDEX IX_OrderDetails_ProductID
        ON dbo.OrderDetails (ProductID) INCLUDE (OrderID, Quantity, UnitPrice, DiscountPct);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Customers_City' AND object_id = OBJECT_ID(N'dbo.Customers'))
    CREATE NONCLUSTERED INDEX IX_Customers_City
        ON dbo.Customers (City);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_Category' AND object_id = OBJECT_ID(N'dbo.Products'))
    CREATE NONCLUSTERED INDEX IX_Products_Category
        ON dbo.Products (Category) INCLUDE (ProductName, UnitPrice, CostPrice);
GO

-- Quick check of what the views and indexes returned/created
SELECT TOP 5 * FROM dbo.vw_CompletedSales ORDER BY OrderDate, OrderDetailID;
SELECT name, type_desc FROM sys.indexes
WHERE object_id IN (OBJECT_ID(N'dbo.Orders'), OBJECT_ID(N'dbo.OrderDetails'), OBJECT_ID(N'dbo.Customers'), OBJECT_ID(N'dbo.Products'))
  AND name IS NOT NULL
ORDER BY OBJECT_NAME(object_id), name;
GO
