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
