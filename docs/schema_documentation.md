# Schema Documentation: BrewRootsDB

Engine: Microsoft SQL Server (T-SQL). Schema: `dbo`.

## Relationships
- One **Customer** places zero or many **Orders** (`Orders.CustomerID` -> `Customers.CustomerID`).
- One **Order** has one or many **OrderDetails** (`OrderDetails.OrderID` -> `Orders.OrderID`).
- One **Product** appears in zero or many **OrderDetails** (`OrderDetails.ProductID` -> `Products.ProductID`).
- `Orders` and `Products` have a many-to-many relationship, resolved by `OrderDetails`.

## dbo.Customers
| Column | Type | Null | Key / Constraint | Notes |
|---|---|---|---|---|
| CustomerID | INT | No | PK | |
| FirstName | VARCHAR(50) | No | | |
| LastName | VARCHAR(50) | No | | |
| Email | VARCHAR(100) | No | UNIQUE | Synthetic `@example.com` |
| City | VARCHAR(50) | No | | 7 cities |
| State | VARCHAR(50) | No | | |
| JoinDate | DATE | No | | |
| LoyaltyTier | VARCHAR(10) | No | CHECK in (Bronze, Silver, Gold); DEFAULT 'Bronze' | |
| IsSubscriber | BIT | No | DEFAULT 0 | Subscription programme member |

## dbo.Products
| Column | Type | Null | Key / Constraint | Notes |
|---|---|---|---|---|
| ProductID | INT | No | PK | |
| ProductName | VARCHAR(100) | No | UNIQUE | |
| Category | VARCHAR(30) | No | CHECK in (Tea, Coffee, Spices, Gift Sets, Accessories) | |
| UnitPrice | DECIMAL(10,2) | No | CHECK > 0 | Current list price |
| CostPrice | DECIMAL(10,2) | No | CHECK >= 0 and <= UnitPrice | Used for gross profit |
| StockQty | INT | No | CHECK >= 0; DEFAULT 0 | |

## dbo.Orders
| Column | Type | Null | Key / Constraint | Notes |
|---|---|---|---|---|
| OrderID | INT | No | PK | |
| CustomerID | INT | No | FK -> Customers | |
| OrderDate | DATE | No | | Sample range Jan-Nov 2026 |
| OrderStatus | VARCHAR(15) | No | CHECK in (Completed, Cancelled, Pending) | Only Completed counts as sales |
| PaymentMethod | VARCHAR(20) | No | CHECK in (UPI, Credit Card, Debit Card, COD, Net Banking) | |

## dbo.OrderDetails
| Column | Type | Null | Key / Constraint | Notes |
|---|---|---|---|---|
| OrderDetailID | INT | No | PK | |
| OrderID | INT | No | FK -> Orders | |
| ProductID | INT | No | FK -> Products | |
| Quantity | INT | No | CHECK > 0 | |
| UnitPrice | DECIMAL(10,2) | No | CHECK > 0 | Price charged at time of sale |
| DiscountPct | DECIMAL(5,2) | No | CHECK between 0 and 50; DEFAULT 0 | |
| | | | UNIQUE (OrderID, ProductID) | A product appears once per order |

## Views
| View | Purpose |
|---|---|
| `vw_OrderLines` | Every order line, any status, with `LineRevenue` and `LineCost` |
| `vw_CompletedSales` | Completed orders only, joined to customer and product attributes, adds `LineProfit` |
| `vw_CustomerSummary` | One row per customer: completed orders, revenue, last order date (includes non-buyers) |
| `vw_MonthlySales` | Monthly completed orders, units, revenue, gross profit |

## Indexes (beyond PK and UNIQUE indexes)
| Index | Table | Columns (INCLUDE) | Supports |
|---|---|---|---|
| IX_Orders_CustomerID_OrderDate | Orders | CustomerID, OrderDate (OrderStatus) | Customer history, repeat-order analysis |
| IX_Orders_OrderDate | Orders | OrderDate (OrderStatus, PaymentMethod) | Monthly trends, date-range filters |
| IX_OrderDetails_ProductID | OrderDetails | ProductID (OrderID, Quantity, UnitPrice, DiscountPct) | Product sales analysis |
| IX_Customers_City | Customers | City | City-wise reports |
| IX_Products_Category | Products | Category (ProductName, UnitPrice, CostPrice) | Category reports |

## Design Notes
- `OrderDetails.UnitPrice` stores the price at time of sale so later price changes do not rewrite history.
- Keys are explicit integers (no IDENTITY) so the sample data and expected outputs are reproducible.
- Statuses and payment methods use CHECK constraints for simplicity; a larger system might use lookup tables.
