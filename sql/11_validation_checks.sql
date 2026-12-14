/* =============================================================================
   11_validation_checks.sql  -  Run after setup to verify the project loaded correctly.
   Every check should return PASS. These are written to verify the sample data
   requirements (not copied from any execution log).
   ============================================================================= */
USE BrewRootsDB;
GO

SELECT 'Customers >= 25'      AS CheckName, CASE WHEN COUNT(*) >= 25 THEN 'PASS' ELSE 'FAIL' END AS Result, COUNT(*) AS Actual FROM dbo.Customers
UNION ALL SELECT 'Products >= 20',      CASE WHEN COUNT(*) >= 20 THEN 'PASS' ELSE 'FAIL' END, COUNT(*) FROM dbo.Products
UNION ALL SELECT 'Orders >= 40',        CASE WHEN COUNT(*) >= 40 THEN 'PASS' ELSE 'FAIL' END, COUNT(*) FROM dbo.Orders
UNION ALL SELECT 'OrderDetails >= 80',  CASE WHEN COUNT(*) >= 80 THEN 'PASS' ELSE 'FAIL' END, COUNT(*) FROM dbo.OrderDetails
UNION ALL SELECT 'Orphan orders (no customer) = 0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END, COUNT(*)
          FROM dbo.Orders o WHERE NOT EXISTS (SELECT 1 FROM dbo.Customers c WHERE c.CustomerID = o.CustomerID)
UNION ALL SELECT 'Orphan order lines = 0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END, COUNT(*)
          FROM dbo.OrderDetails d WHERE NOT EXISTS (SELECT 1 FROM dbo.Orders o WHERE o.OrderID = d.OrderID)
                                     OR NOT EXISTS (SELECT 1 FROM dbo.Products p WHERE p.ProductID = d.ProductID)
UNION ALL SELECT 'Orders without lines = 0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END, COUNT(*)
          FROM dbo.Orders o WHERE NOT EXISTS (SELECT 1 FROM dbo.OrderDetails d WHERE d.OrderID = o.OrderID)
UNION ALL SELECT 'Orders dated before customer JoinDate = 0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END, COUNT(*)
          FROM dbo.Orders o JOIN dbo.Customers c ON c.CustomerID = o.CustomerID WHERE o.OrderDate < c.JoinDate
UNION ALL SELECT 'Cancelled orders excluded from vw_CompletedSales', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END, COUNT(*)
          FROM dbo.vw_CompletedSales s JOIN dbo.Orders o ON o.OrderID = s.OrderID WHERE o.OrderStatus <> 'Completed'
UNION ALL SELECT 'View revenue = manual revenue',
          CASE WHEN (SELECT SUM(LineRevenue) FROM dbo.vw_CompletedSales) =
                    (SELECT SUM(CAST(d.Quantity * d.UnitPrice * (1 - d.DiscountPct / 100.0) AS DECIMAL(12,2)))
                     FROM dbo.OrderDetails d JOIN dbo.Orders o ON o.OrderID = d.OrderID WHERE o.OrderStatus = 'Completed')
               THEN 'PASS' ELSE 'FAIL' END, NULL;
GO
