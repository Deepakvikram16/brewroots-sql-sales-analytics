/* =============================================================================
   04_basic_queries.sql  -  SELECT, WHERE, ORDER BY, DISTINCT, TOP, LIKE, BETWEEN, IN
   ============================================================================= */
USE BrewRootsDB;
GO

-- Q1. All customers in Bengaluru, newest members first
SELECT CustomerID, FirstName, LastName, City, JoinDate, LoyaltyTier
FROM   dbo.Customers
WHERE  City = 'Bengaluru'
ORDER BY JoinDate DESC;

-- Q2. Distinct cities we serve
SELECT DISTINCT City, State
FROM   dbo.Customers
ORDER BY State, City;

-- Q3. Premium products (price >= 500), most expensive first
SELECT ProductName, Category, UnitPrice
FROM   dbo.Products
WHERE  UnitPrice >= 500
ORDER BY UnitPrice DESC;

-- Q4. Products with names containing 'Coffee' or 'Tea' (LIKE)
SELECT ProductID, ProductName, Category
FROM   dbo.Products
WHERE  ProductName LIKE '%Coffee%' OR ProductName LIKE '% Tea %'
ORDER BY Category, ProductName;

-- Q5. Orders placed in Q2 2026 (BETWEEN on a date range)
SELECT OrderID, CustomerID, OrderDate, OrderStatus, PaymentMethod
FROM   dbo.Orders
WHERE  OrderDate BETWEEN '2026-04-01' AND '2026-06-30'
ORDER BY OrderDate;

-- Q6. Cancelled or pending orders (IN)
SELECT OrderID, CustomerID, OrderDate, OrderStatus
FROM   dbo.Orders
WHERE  OrderStatus IN ('Cancelled', 'Pending')
ORDER BY OrderStatus, OrderDate;

-- Q7. Gold-tier subscribers
SELECT CustomerID, FirstName + ' ' + LastName AS CustomerName, City
FROM   dbo.Customers
WHERE  LoyaltyTier = 'Gold' AND IsSubscriber = 1;

-- Q8. Five lowest-stock products (TOP)
SELECT TOP 5 ProductName, Category, StockQty
FROM   dbo.Products
ORDER BY StockQty ASC, ProductName;

-- Q9. Order lines with a discount of 10% or more
SELECT OrderDetailID, OrderID, ProductID, Quantity, DiscountPct
FROM   dbo.OrderDetails
WHERE  DiscountPct >= 10
ORDER BY DiscountPct DESC, OrderDetailID;
GO
