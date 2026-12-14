/* =============================================================================
   BrewRoots_Complete_Project.sql
   BrewRoots: Retail Sales and Customer Analytics using SQL (Microsoft SQL Server / T-SQL)
   -----------------------------------------------------------------------------
   One-file version of the whole project, in correct execution order:
     Part 1  Database, tables, sample data      (scripts 00-02)
     Part 2  Views and indexes                  (script 03)
     Part 3  Analysis queries                   (scripts 04-10)
     Part 4  Validation checks                  (script 11)
   Run with F5 in SSMS. Re-runnable: tables are dropped and recreated; the database
   itself is only created if it does not exist.
   STATUS: not executed on SQL Server by the author of this file. See README > Validation.
   Synthetic data only. Personal portfolio project.
   ============================================================================= */

/* ################ 00_create_database.sql ################ */
/* =============================================================================
   00_create_database.sql
   Project : BrewRoots - Retail Sales and Customer Analytics (SQL Server / T-SQL)
   Purpose : Creates the database (only if it does not already exist).
   Note    : Uses the server's default file locations. No existing DB is dropped.
   ============================================================================= */
IF DB_ID(N'BrewRootsDB') IS NULL
BEGIN
    CREATE DATABASE BrewRootsDB;
END
GO

USE BrewRootsDB;
GO
GO

/* ################ 01_create_tables.sql ################ */
/* =============================================================================
   01_create_tables.sql
   Project : BrewRoots - Retail Sales and Customer Analytics (SQL Server / T-SQL)
   Purpose : Creates the four core tables with keys and constraints.
   Re-runnable: drops the tables first (child -> parent order).
   Revenue definition used across the whole project:
       LineRevenue = Quantity * UnitPrice * (1 - DiscountPct / 100)
       Only orders with OrderStatus = 'Completed' count as sales.
   ============================================================================= */
USE BrewRootsDB;
GO

IF OBJECT_ID(N'dbo.OrderDetails', N'U') IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID(N'dbo.Orders',       N'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID(N'dbo.Products',     N'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID(N'dbo.Customers',    N'U') IS NOT NULL DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID   INT           NOT NULL,
    FirstName    VARCHAR(50)   NOT NULL,
    LastName     VARCHAR(50)   NOT NULL,
    Email        VARCHAR(100)  NOT NULL,
    City         VARCHAR(50)   NOT NULL,
    State        VARCHAR(50)   NOT NULL,
    JoinDate     DATE          NOT NULL,
    LoyaltyTier  VARCHAR(10)   NOT NULL CONSTRAINT DF_Customers_Tier DEFAULT ('Bronze'),
    IsSubscriber BIT           NOT NULL CONSTRAINT DF_Customers_Sub  DEFAULT (0),
    CONSTRAINT PK_Customers PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email),
    CONSTRAINT CK_Customers_Tier CHECK (LoyaltyTier IN ('Bronze','Silver','Gold'))
);
GO

CREATE TABLE dbo.Products (
    ProductID    INT            NOT NULL,
    ProductName  VARCHAR(100)   NOT NULL,
    Category     VARCHAR(30)    NOT NULL,
    UnitPrice    DECIMAL(10,2)  NOT NULL,
    CostPrice    DECIMAL(10,2)  NOT NULL,
    StockQty     INT            NOT NULL CONSTRAINT DF_Products_Stock DEFAULT (0),
    CONSTRAINT PK_Products PRIMARY KEY (ProductID),
    CONSTRAINT UQ_Products_Name UNIQUE (ProductName),
    CONSTRAINT CK_Products_Category CHECK (Category IN ('Tea','Coffee','Spices','Gift Sets','Accessories')),
    CONSTRAINT CK_Products_Price CHECK (UnitPrice > 0),
    CONSTRAINT CK_Products_Cost  CHECK (CostPrice >= 0 AND CostPrice <= UnitPrice),
    CONSTRAINT CK_Products_Stock CHECK (StockQty >= 0)
);
GO

CREATE TABLE dbo.Orders (
    OrderID       INT          NOT NULL,
    CustomerID    INT          NOT NULL,
    OrderDate     DATE         NOT NULL,
    OrderStatus   VARCHAR(15)  NOT NULL,
    PaymentMethod VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Orders PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers (CustomerID),
    CONSTRAINT CK_Orders_Status CHECK (OrderStatus IN ('Completed','Cancelled','Pending')),
    CONSTRAINT CK_Orders_Payment CHECK (PaymentMethod IN ('UPI','Credit Card','Debit Card','COD','Net Banking'))
);
GO

CREATE TABLE dbo.OrderDetails (
    OrderDetailID INT            NOT NULL,
    OrderID       INT            NOT NULL,
    ProductID     INT            NOT NULL,
    Quantity      INT            NOT NULL,
    UnitPrice     DECIMAL(10,2)  NOT NULL,   -- price charged at time of sale
    DiscountPct   DECIMAL(5,2)   NOT NULL CONSTRAINT DF_OD_Discount DEFAULT (0),
    CONSTRAINT PK_OrderDetails PRIMARY KEY (OrderDetailID),
    CONSTRAINT FK_OD_Orders   FOREIGN KEY (OrderID)   REFERENCES dbo.Orders (OrderID),
    CONSTRAINT FK_OD_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products (ProductID),
    CONSTRAINT UQ_OD_Order_Product UNIQUE (OrderID, ProductID),
    CONSTRAINT CK_OD_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OD_Price    CHECK (UnitPrice > 0),
    CONSTRAINT CK_OD_Discount CHECK (DiscountPct >= 0 AND DiscountPct <= 50)
);
GO
GO

/* ################ 02_insert_sample_data.sql ################ */
/* =============================================================================
   02_insert_sample_data.sql
   Project : BrewRoots - Retail Sales and Customer Analytics (SQL Server / T-SQL)
   Purpose : Loads synthetic sample data. All names/emails are fictional
             (example.com domain). Data is deterministic and FK-consistent.
   Volumes : 28 customers | 22 products | 45 orders | 108 order lines
   Built-in scenarios for analysis:
     - 4 customers who never ordered (IDs 4, 8, 24, 28)
     - 4 products never ordered (Tulsi Ginger Tea, Coffee Decoction Concentrate,
       Festive Spice Hamper, Ceramic Chai Mug Set)
     - 5 Cancelled and 2 Pending orders (excluded from revenue)
     - No orders in August 2026 (a deliberate gap, used by the calendar CTE demo)
     - Repeat and one-time buyers across 7 cities
   ============================================================================= */
USE BrewRootsDB;
GO

-- Customers (28 rows)
INSERT INTO dbo.Customers (CustomerID, FirstName, LastName, Email, City, State, JoinDate, LoyaltyTier, IsSubscriber) VALUES
(1, 'Aarav', 'Mehta', 'aarav.mehta@example.com', 'Mumbai', 'Maharashtra', '2025-02-11', 'Gold', 1),
(2, 'Priya', 'Nair', 'priya.nair@example.com', 'Mumbai', 'Maharashtra', '2025-11-28', 'Bronze', 0),
(3, 'Rohan', 'Desai', 'rohan.desai@example.com', 'Mumbai', 'Maharashtra', '2025-10-20', 'Gold', 0),
(4, 'Sneha', 'Kulkarni', 'sneha.kulkarni@example.com', 'Mumbai', 'Maharashtra', '2025-10-18', 'Silver', 1),
(5, 'Vikram', 'Singh', 'vikram.singh@example.com', 'Delhi', 'Delhi', '2025-08-08', 'Bronze', 1),
(6, 'Ananya', 'Gupta', 'ananya.gupta@example.com', 'Delhi', 'Delhi', '2025-02-04', 'Silver', 0),
(7, 'Karan', 'Malhotra', 'karan.malhotra@example.com', 'Delhi', 'Delhi', '2025-08-01', 'Silver', 1),
(8, 'Neha', 'Kapoor', 'neha.kapoor@example.com', 'Delhi', 'Delhi', '2025-06-07', 'Silver', 0),
(9, 'Arjun', 'Reddy', 'arjun.reddy@example.com', 'Bengaluru', 'Karnataka', '2025-06-12', 'Silver', 1),
(10, 'Divya', 'Iyer', 'divya.iyer@example.com', 'Bengaluru', 'Karnataka', '2025-09-21', 'Bronze', 1),
(11, 'Rahul', 'Shetty', 'rahul.shetty@example.com', 'Bengaluru', 'Karnataka', '2025-06-03', 'Gold', 1),
(12, 'Meera', 'Krishnan', 'meera.krishnan@example.com', 'Bengaluru', 'Karnataka', '2025-05-10', 'Silver', 0),
(13, 'Karthik', 'Subramanian', 'karthik.subramanian@example.com', 'Chennai', 'Tamil Nadu', '2025-11-23', 'Gold', 0),
(14, 'Lakshmi', 'Narayanan', 'lakshmi.narayanan@example.com', 'Chennai', 'Tamil Nadu', '2025-01-28', 'Silver', 0),
(15, 'Surya', 'Prakash', 'surya.prakash@example.com', 'Chennai', 'Tamil Nadu', '2025-08-14', 'Bronze', 0),
(16, 'Harini', 'Ravi', 'harini.ravi@example.com', 'Chennai', 'Tamil Nadu', '2025-10-18', 'Silver', 0),
(17, 'Sai', 'Teja', 'sai.teja@example.com', 'Hyderabad', 'Telangana', '2025-07-17', 'Gold', 0),
(18, 'Pooja', 'Rao', 'pooja.rao@example.com', 'Hyderabad', 'Telangana', '2025-07-17', 'Silver', 0),
(19, 'Imran', 'Khan', 'imran.khan@example.com', 'Hyderabad', 'Telangana', '2025-10-16', 'Gold', 1),
(20, 'Swathi', 'Reddy', 'swathi.reddy@example.com', 'Hyderabad', 'Telangana', '2025-01-19', 'Bronze', 0),
(21, 'Aditya', 'Joshi', 'aditya.joshi@example.com', 'Pune', 'Maharashtra', '2025-01-23', 'Gold', 1),
(22, 'Shruti', 'Patil', 'shruti.patil@example.com', 'Pune', 'Maharashtra', '2025-02-23', 'Gold', 0),
(23, 'Nikhil', 'Deshmukh', 'nikhil.deshmukh@example.com', 'Pune', 'Maharashtra', '2025-08-05', 'Silver', 0),
(24, 'Isha', 'Bhosale', 'isha.bhosale@example.com', 'Pune', 'Maharashtra', '2025-02-21', 'Silver', 1),
(25, 'Soumya', 'Banerjee', 'soumya.banerjee@example.com', 'Kolkata', 'West Bengal', '2025-08-23', 'Gold', 0),
(26, 'Debashis', 'Roy', 'debashis.roy@example.com', 'Kolkata', 'West Bengal', '2025-09-13', 'Silver', 1),
(27, 'Ritika', 'Sen', 'ritika.sen@example.com', 'Kolkata', 'West Bengal', '2025-11-17', 'Silver', 0),
(28, 'Amit', 'Chatterjee', 'amit.chatterjee@example.com', 'Kolkata', 'West Bengal', '2025-07-07', 'Silver', 0);
GO

-- Products (22 rows)
INSERT INTO dbo.Products (ProductID, ProductName, Category, UnitPrice, CostPrice, StockQty) VALUES
(1, 'Darjeeling First Flush Tea 100g', 'Tea', 450.00, 270.00, 27),
(2, 'Assam CTC Strong Tea 250g', 'Tea', 220.00, 130.00, 33),
(3, 'Nilgiri Green Tea 100g', 'Tea', 320.00, 190.00, 63),
(4, 'Masala Chai Blend 200g', 'Tea', 260.00, 150.00, 22),
(5, 'Kashmiri Kahwa 50g', 'Tea', 540.00, 330.00, 142),
(6, 'Tulsi Ginger Herbal Tea 100g', 'Tea', 280.00, 160.00, 158),
(7, 'Coorg Arabica Beans 250g', 'Coffee', 520.00, 310.00, 18),
(8, 'Mysore Nuggets Peaberry 250g', 'Coffee', 580.00, 350.00, 76),
(9, 'South Indian Filter Coffee Powder 500g', 'Coffee', 480.00, 290.00, 22),
(10, 'Monsooned Malabar Beans 250g', 'Coffee', 610.00, 380.00, 149),
(11, 'Coffee Decoction Concentrate 200ml', 'Coffee', 340.00, 200.00, 144),
(12, 'Malabar Black Pepper 100g', 'Spices', 180.00, 100.00, 155),
(13, 'Kerala Green Cardamom 50g', 'Spices', 390.00, 240.00, 152),
(14, 'Kashmiri Saffron 1g', 'Spices', 320.00, 200.00, 136),
(15, 'Guntur Red Chilli Powder 250g', 'Spices', 140.00, 80.00, 167),
(16, 'Lakadong Turmeric 200g', 'Spices', 210.00, 120.00, 194),
(17, 'Chai Lover Gift Box', 'Gift Sets', 1450.00, 900.00, 33),
(18, 'Coffee Explorer Sampler', 'Gift Sets', 1250.00, 780.00, 99),
(19, 'Festive Spice Hamper', 'Gift Sets', 1800.00, 1150.00, 106),
(20, 'Brass Tumbler and Dabara Set', 'Accessories', 950.00, 580.00, 142),
(21, 'Stainless Steel Coffee Filter', 'Accessories', 690.00, 410.00, 50),
(22, 'Ceramic Chai Mug Set of 2', 'Accessories', 799.00, 470.00, 137);
GO

-- Orders (45 rows)
INSERT INTO dbo.Orders (OrderID, CustomerID, OrderDate, OrderStatus, PaymentMethod) VALUES
(1, 3, '2026-01-11', 'Completed', 'Debit Card'),
(2, 14, '2026-01-16', 'Cancelled', 'UPI'),
(3, 14, '2026-01-17', 'Completed', 'UPI'),
(4, 5, '2026-02-10', 'Completed', 'Credit Card'),
(5, 25, '2026-02-15', 'Completed', 'COD'),
(6, 3, '2026-02-22', 'Completed', 'UPI'),
(7, 26, '2026-03-04', 'Completed', 'UPI'),
(8, 13, '2026-03-11', 'Completed', 'UPI'),
(9, 2, '2026-03-16', 'Cancelled', 'Credit Card'),
(10, 20, '2026-03-30', 'Completed', 'Net Banking'),
(11, 9, '2026-04-15', 'Cancelled', 'COD'),
(12, 5, '2026-04-19', 'Completed', 'UPI'),
(13, 10, '2026-04-20', 'Completed', 'UPI'),
(14, 20, '2026-04-26', 'Cancelled', 'Credit Card'),
(15, 21, '2026-05-05', 'Completed', 'Credit Card'),
(16, 15, '2026-05-06', 'Completed', 'Credit Card'),
(17, 27, '2026-05-07', 'Completed', 'Credit Card'),
(18, 15, '2026-05-17', 'Completed', 'UPI'),
(19, 21, '2026-05-19', 'Completed', 'UPI'),
(20, 1, '2026-06-11', 'Completed', 'UPI'),
(21, 26, '2026-06-14', 'Completed', 'UPI'),
(22, 7, '2026-06-15', 'Completed', 'UPI'),
(23, 25, '2026-06-20', 'Completed', 'Credit Card'),
(24, 16, '2026-07-03', 'Completed', 'UPI'),
(25, 16, '2026-07-08', 'Completed', 'Credit Card'),
(26, 12, '2026-07-20', 'Completed', 'COD'),
(27, 19, '2026-07-22', 'Completed', 'COD'),
(28, 14, '2026-07-23', 'Completed', 'UPI'),
(29, 22, '2026-09-02', 'Completed', 'UPI'),
(30, 6, '2026-09-07', 'Completed', 'COD'),
(31, 21, '2026-09-13', 'Completed', 'UPI'),
(32, 23, '2026-09-18', 'Completed', 'Debit Card'),
(33, 17, '2026-09-21', 'Completed', 'COD'),
(34, 11, '2026-10-02', 'Cancelled', 'UPI'),
(35, 15, '2026-10-06', 'Completed', 'Debit Card'),
(36, 23, '2026-10-15', 'Completed', 'UPI'),
(37, 1, '2026-10-18', 'Completed', 'Debit Card'),
(38, 12, '2026-10-21', 'Completed', 'Debit Card'),
(39, 26, '2026-10-29', 'Completed', 'Credit Card'),
(40, 20, '2026-10-30', 'Completed', 'Credit Card'),
(41, 15, '2026-11-07', 'Completed', 'Debit Card'),
(42, 3, '2026-11-16', 'Completed', 'UPI'),
(43, 1, '2026-11-21', 'Completed', 'COD'),
(44, 10, '2026-11-25', 'Pending', 'UPI'),
(45, 18, '2026-11-28', 'Pending', 'Credit Card');
GO

-- OrderDetails (108 rows)
INSERT INTO dbo.OrderDetails (OrderDetailID, OrderID, ProductID, Quantity, UnitPrice, DiscountPct) VALUES
(1, 1, 1, 1, 450.00, 15.00),
(2, 2, 8, 1, 580.00, 15.00),
(3, 2, 9, 1, 480.00, 0.00),
(4, 3, 1, 2, 450.00, 15.00),
(5, 3, 4, 1, 260.00, 0.00),
(6, 4, 4, 1, 260.00, 0.00),
(7, 5, 5, 2, 540.00, 5.00),
(8, 5, 9, 2, 480.00, 10.00),
(9, 5, 18, 1, 1250.00, 5.00),
(10, 6, 3, 3, 320.00, 0.00),
(11, 6, 7, 2, 520.00, 15.00),
(12, 7, 4, 1, 260.00, 15.00),
(13, 7, 21, 1, 690.00, 10.00),
(14, 8, 4, 2, 260.00, 15.00),
(15, 8, 5, 2, 540.00, 0.00),
(16, 8, 16, 1, 210.00, 5.00),
(17, 9, 9, 1, 480.00, 5.00),
(18, 9, 17, 1, 1450.00, 0.00),
(19, 10, 1, 1, 450.00, 5.00),
(20, 10, 2, 2, 220.00, 10.00),
(21, 11, 2, 1, 220.00, 5.00),
(22, 11, 7, 1, 520.00, 5.00),
(23, 12, 1, 2, 450.00, 5.00),
(24, 12, 3, 2, 320.00, 5.00),
(25, 12, 12, 3, 180.00, 15.00),
(26, 13, 1, 1, 450.00, 0.00),
(27, 13, 4, 3, 260.00, 0.00),
(28, 14, 9, 1, 480.00, 0.00),
(29, 14, 10, 1, 610.00, 5.00),
(30, 14, 15, 2, 140.00, 0.00),
(31, 14, 20, 1, 950.00, 15.00),
(32, 15, 21, 1, 690.00, 0.00),
(33, 16, 15, 1, 140.00, 0.00),
(34, 16, 17, 1, 1450.00, 0.00),
(35, 16, 18, 1, 1250.00, 0.00),
(36, 17, 3, 2, 320.00, 5.00),
(37, 17, 5, 2, 540.00, 15.00),
(38, 18, 2, 1, 220.00, 0.00),
(39, 18, 4, 3, 260.00, 15.00),
(40, 18, 7, 3, 520.00, 5.00),
(41, 19, 1, 1, 450.00, 10.00),
(42, 19, 9, 1, 480.00, 10.00),
(43, 19, 13, 2, 390.00, 0.00),
(44, 20, 10, 1, 610.00, 0.00),
(45, 20, 15, 3, 140.00, 5.00),
(46, 21, 14, 2, 320.00, 5.00),
(47, 21, 20, 1, 950.00, 0.00),
(48, 22, 1, 2, 450.00, 15.00),
(49, 22, 4, 1, 260.00, 0.00),
(50, 22, 5, 1, 540.00, 0.00),
(51, 23, 3, 2, 320.00, 0.00),
(52, 23, 20, 2, 950.00, 10.00),
(53, 24, 7, 3, 520.00, 5.00),
(54, 24, 14, 1, 320.00, 5.00),
(55, 25, 4, 1, 260.00, 0.00),
(56, 26, 8, 1, 580.00, 0.00),
(57, 26, 9, 1, 480.00, 0.00),
(58, 26, 16, 1, 210.00, 0.00),
(59, 27, 1, 1, 450.00, 15.00),
(60, 27, 4, 2, 260.00, 5.00),
(61, 27, 5, 1, 540.00, 0.00),
(62, 28, 2, 1, 220.00, 15.00),
(63, 28, 5, 1, 540.00, 15.00),
(64, 28, 17, 1, 1450.00, 5.00),
(65, 29, 1, 2, 450.00, 15.00),
(66, 29, 21, 1, 690.00, 15.00),
(67, 30, 3, 1, 320.00, 10.00),
(68, 30, 7, 2, 520.00, 5.00),
(69, 30, 9, 1, 480.00, 0.00),
(70, 31, 7, 3, 520.00, 15.00),
(71, 31, 16, 2, 210.00, 5.00),
(72, 32, 3, 2, 320.00, 10.00),
(73, 32, 7, 1, 520.00, 0.00),
(74, 32, 9, 1, 480.00, 0.00),
(75, 33, 7, 1, 520.00, 10.00),
(76, 33, 15, 1, 140.00, 0.00),
(77, 34, 2, 1, 220.00, 0.00),
(78, 34, 4, 1, 260.00, 0.00),
(79, 34, 7, 2, 520.00, 0.00),
(80, 34, 9, 1, 480.00, 15.00),
(81, 35, 10, 1, 610.00, 0.00),
(82, 35, 15, 1, 140.00, 10.00),
(83, 35, 17, 1, 1450.00, 5.00),
(84, 35, 20, 2, 950.00, 0.00),
(85, 36, 2, 2, 220.00, 5.00),
(86, 36, 10, 1, 610.00, 15.00),
(87, 37, 1, 2, 450.00, 10.00),
(88, 37, 7, 1, 520.00, 15.00),
(89, 37, 15, 3, 140.00, 0.00),
(90, 38, 3, 1, 320.00, 0.00),
(91, 39, 3, 2, 320.00, 0.00),
(92, 39, 5, 1, 540.00, 0.00),
(93, 39, 9, 3, 480.00, 0.00),
(94, 40, 3, 2, 320.00, 10.00),
(95, 40, 4, 2, 260.00, 0.00),
(96, 40, 9, 1, 480.00, 0.00),
(97, 41, 1, 3, 450.00, 5.00),
(98, 41, 4, 2, 260.00, 0.00),
(99, 41, 8, 1, 580.00, 0.00),
(100, 41, 9, 2, 480.00, 0.00),
(101, 42, 4, 2, 260.00, 0.00),
(102, 42, 5, 1, 540.00, 15.00),
(103, 43, 7, 1, 520.00, 5.00),
(104, 43, 14, 2, 320.00, 5.00),
(105, 44, 9, 2, 480.00, 10.00),
(106, 44, 14, 2, 320.00, 10.00),
(107, 45, 8, 3, 580.00, 5.00),
(108, 45, 15, 1, 140.00, 5.00);
GO
GO

/* ################ 03_views_and_indexes.sql ################ */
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
GO

/* ################ 04_basic_queries.sql ################ */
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
GO

/* ################ 05_aggregate_queries.sql ################ */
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
GO

/* ################ 06_joins.sql ################ */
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
GO

/* ################ 07_subqueries.sql ################ */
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
GO

/* ################ 08_ctes_and_case.sql ################ */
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
GO

/* ################ 09_window_functions.sql ################ */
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
GO

/* ################ 10_business_analysis.sql ################ */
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
GO

/* ################ 11_validation_checks.sql ################ */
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
GO
