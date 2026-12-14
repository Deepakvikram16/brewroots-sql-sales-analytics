/* =============================================================================
   07_subqueries.sql  -  scalar, IN, EXISTS / NOT EXISTS, correlated, derived table
   ============================================================================= */
USE BrewRootsDB;
GO

-- S1. Scalar subquery: products priced above the average product price
SELECT ProductName, Category, UnitPrice
FROM   dbo.Products
WHERE  UnitPrice > (SELECT AVG(UnitPrice) FROM dbo.Products)
ORDER BY UnitPrice DESC;

-- S2. IN: customers who have bought anything from the 'Coffee' category (completed orders)
SELECT CustomerID, FirstName + ' ' + LastName AS CustomerName, City
FROM   dbo.Customers
WHERE  CustomerID IN (SELECT CustomerID
                      FROM   dbo.vw_CompletedSales
                      WHERE  Category = 'Coffee')
ORDER BY CustomerID;

-- S3. NOT EXISTS: customers who have never placed an order
SELECT c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName, c.City
FROM   dbo.Customers c
WHERE  NOT EXISTS (SELECT 1 FROM dbo.Orders o WHERE o.CustomerID = c.CustomerID)
ORDER BY c.CustomerID;

-- S4. EXISTS: customers who had at least one cancelled order
SELECT c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName
FROM   dbo.Customers c
WHERE  EXISTS (SELECT 1 FROM dbo.Orders o
               WHERE  o.CustomerID = c.CustomerID AND o.OrderStatus = 'Cancelled')
ORDER BY c.CustomerID;

-- S5. Correlated subquery: each customer's most recent completed order date
SELECT c.CustomerID, c.FirstName + ' ' + c.LastName AS CustomerName,
       (SELECT MAX(o.OrderDate)
        FROM   dbo.Orders o
        WHERE  o.CustomerID = c.CustomerID AND o.OrderStatus = 'Completed') AS LastCompletedOrder
FROM   dbo.Customers c
ORDER BY LastCompletedOrder DESC, c.CustomerID;

-- S6. Subquery with comparison: completed orders larger than the average order value
SELECT OrderID, SUM(LineRevenue) AS OrderValue
FROM   dbo.vw_CompletedSales
GROUP BY OrderID
HAVING SUM(LineRevenue) > (SELECT AVG(v.OrderValue)
                           FROM  (SELECT SUM(LineRevenue) AS OrderValue
                                  FROM   dbo.vw_CompletedSales
                                  GROUP BY OrderID) v)
ORDER BY OrderValue DESC;

-- S7. Derived table: revenue per city, keeping only cities above the average city revenue
SELECT t.City, t.Revenue
FROM  (SELECT City, SUM(LineRevenue) AS Revenue
       FROM   dbo.vw_CompletedSales
       GROUP BY City) t
WHERE t.Revenue > (SELECT AVG(Revenue)
                   FROM  (SELECT SUM(LineRevenue) AS Revenue
                          FROM   dbo.vw_CompletedSales
                          GROUP BY City) a)
ORDER BY t.Revenue DESC;
GO
