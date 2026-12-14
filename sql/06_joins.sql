/* =============================================================================
   06_joins.sql  -  INNER, LEFT, RIGHT, FULL OUTER, CROSS and SELF joins
   ============================================================================= */
USE BrewRootsDB;
GO

-- J1. INNER JOIN: order lines with customer and product names (first 15 lines)
SELECT TOP 15
       o.OrderID, o.OrderDate, c.FirstName + ' ' + c.LastName AS CustomerName,
       p.ProductName, od.Quantity, od.UnitPrice
FROM   dbo.Orders o
INNER JOIN dbo.Customers    c  ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderDetails od ON od.OrderID   = o.OrderID
INNER JOIN dbo.Products     p  ON p.ProductID  = od.ProductID
ORDER BY o.OrderID, p.ProductName;

-- J2. LEFT JOIN: every customer with their number of orders (0 for non-buyers, any status)
SELECT c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName, c.City,
       COUNT(o.OrderID) AS TotalOrders
FROM   dbo.Customers c
LEFT JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName, c.City
ORDER BY TotalOrders ASC, c.CustomerID;

-- J3. LEFT JOIN + IS NULL (anti-join): products that never appear on any order line
SELECT p.ProductID, p.ProductName, p.Category
FROM   dbo.Products p
LEFT JOIN dbo.OrderDetails od ON od.ProductID = p.ProductID
WHERE  od.OrderDetailID IS NULL
ORDER BY p.ProductID;

-- J4. RIGHT JOIN: same result as J2 written from the Orders side
SELECT c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName, COUNT(o.OrderID) AS TotalOrders
FROM   dbo.Orders o
RIGHT JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName
ORDER BY TotalOrders ASC, c.CustomerID;

-- J5. FULL OUTER JOIN: customers vs orders - shows unmatched rows on either side.
--     With enforced foreign keys there are no orders without a customer, so
--     only the customer-side NULLs appear; this is a useful data-integrity check.
SELECT c.CustomerID, c.City, o.OrderID
FROM   dbo.Customers c
FULL OUTER JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
WHERE  c.CustomerID IS NULL OR o.OrderID IS NULL;

-- J6. CROSS JOIN: every city x category combination, then LEFT JOIN to sales
--     (shows combinations with zero completed revenue)
SELECT ci.City, ca.Category, ISNULL(SUM(s.LineRevenue), 0) AS Revenue
FROM  (SELECT DISTINCT City FROM dbo.Customers) ci
CROSS JOIN (SELECT DISTINCT Category FROM dbo.Products) ca
LEFT JOIN dbo.vw_CompletedSales s ON s.City = ci.City AND s.Category = ca.Category
GROUP BY ci.City, ca.Category
ORDER BY ci.City, ca.Category;

-- J7. SELF JOIN: pairs of customers living in the same city (each pair once)
SELECT a.City, a.FirstName + ' ' + a.LastName AS CustomerA, b.FirstName + ' ' + b.LastName AS CustomerB
FROM   dbo.Customers a
INNER JOIN dbo.Customers b ON a.City = b.City AND a.CustomerID < b.CustomerID
WHERE  a.City = 'Chennai'
ORDER BY a.CustomerID, b.CustomerID;
GO
