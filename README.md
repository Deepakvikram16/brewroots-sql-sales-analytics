# BrewRoots: Retail Sales and Customer Analytics using SQL

A personal portfolio project built in **Microsoft SQL Server (T-SQL)**. It models **BrewRoots**, a fictional online store selling Indian specialty tea, coffee, spices, gift sets and brewing accessories, and answers 19 real-world business questions about sales, customers and products.

> **Data disclaimer:** BrewRoots is a fictional brand. All customers, emails (`@example.com`), products and orders are synthetic and were created for learning and portfolio purposes only. This is a personal project, not work done for an employer.

> **Testing status (please read):** The scripts were **not executed on a SQL Server instance** during creation. What *was* done: (1) all T-SQL was syntax-parsed with a T-SQL parser, (2) the same data and query logic were run on a SQLite replica to cross-check results, which is where `expected_output/expected_output.md` comes from. See [Validation](#validation) for how to verify on your own SQL Server in under two minutes.

---

## Table of Contents
1. [Problem Statement](#problem-statement)
2. [Objectives](#objectives)
3. [Technologies Used](#technologies-used)
4. [Database Schema](#database-schema)
5. [ER Diagram](#er-diagram)
6. [SQL Concepts Demonstrated](#sql-concepts-demonstrated)
7. [Business Questions Answered](#business-questions-answered)
8. [Project Structure](#project-structure)
9. [How to Run](#how-to-run)
10. [Validation](#validation)
11. [Sample Outputs](#sample-outputs)
12. [Key Insights from the Sample Data](#key-insights-from-the-sample-data)
13. [Key Learnings](#key-learnings)

---

## Problem Statement
A small direct-to-consumer brand sells online across seven Indian cities. Order data sits in transactional tables, but the owner cannot easily answer questions such as: *Which products and cities drive revenue? How many customers come back? Which products are sitting unsold? What do discounts do to margin?* This project builds the database and the SQL needed to answer those questions reliably.

## Objectives
- Design a normalised relational schema with proper keys and constraints.
- Load realistic, internally consistent synthetic data.
- Define **one consistent revenue rule** and implement it once, in a view.
- Demonstrate core and intermediate T-SQL skills through clear, commented queries.
- Produce business insights, not just query syntax.

## Technologies Used
| Area | Tool |
|---|---|
| Database engine | Microsoft SQL Server (2017 or later recommended) |
| Language | T-SQL |
| Client | SQL Server Management Studio (SSMS) or Azure Data Studio |
| Documentation | Markdown, Mermaid |

## Database Schema
Four tables (full column-level detail in [`docs/schema_documentation.md`](docs/schema_documentation.md)):

| Table | Rows | Purpose |
|---|---|---|
| `Customers` | 28 | Customer profile, city, loyalty tier, subscriber flag |
| `Products` | 22 | Catalogue with price, cost price and stock |
| `Orders` | 45 | Order header: customer, date, status, payment method |
| `OrderDetails` | 108 | Order lines: product, quantity, price at sale, discount |

**Revenue rule (used everywhere):**

```
LineRevenue = Quantity x UnitPrice x (1 - DiscountPct / 100)
Counted only where Orders.OrderStatus = 'Completed'   (Cancelled and Pending are excluded)
Gross Profit = LineRevenue - (Quantity x Products.CostPrice)
```

This rule lives in the views `vw_OrderLines` and `vw_CompletedSales`, so every report agrees.

## ER Diagram
```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDERDETAILS : contains
    PRODUCTS ||--o{ ORDERDETAILS : "appears in"

    CUSTOMERS {
        int CustomerID PK
        varchar FirstName
        varchar LastName
        varchar Email UK
        varchar City
        varchar State
        date JoinDate
        varchar LoyaltyTier
        bit IsSubscriber
    }
    PRODUCTS {
        int ProductID PK
        varchar ProductName UK
        varchar Category
        decimal UnitPrice
        decimal CostPrice
        int StockQty
    }
    ORDERS {
        int OrderID PK
        int CustomerID FK
        date OrderDate
        varchar OrderStatus
        varchar PaymentMethod
    }
    ORDERDETAILS {
        int OrderDetailID PK
        int OrderID FK
        int ProductID FK
        int Quantity
        decimal UnitPrice
        decimal DiscountPct
    }
```

## SQL Concepts Demonstrated
| Concept | Where |
|---|---|
| SELECT, WHERE, ORDER BY, DISTINCT, TOP, LIKE, BETWEEN, IN | `04_basic_queries.sql` |
| COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING | `05_aggregate_queries.sql` |
| INNER, LEFT, RIGHT, FULL OUTER, CROSS, SELF joins | `06_joins.sql` |
| Scalar, IN, EXISTS / NOT EXISTS, correlated subqueries, derived tables | `07_subqueries.sql` |
| CTEs (single, multiple, recursive) and CASE | `08_ctes_and_case.sql` |
| ROW_NUMBER, RANK, DENSE_RANK, PARTITION BY, running totals, LAG, NTILE, moving average | `09_window_functions.sql` |
| Business analysis combining the above | `10_business_analysis.sql` |
| Views, nonclustered indexes with INCLUDE columns | `03_views_and_indexes.sql` |
| PK, FK, UNIQUE, CHECK, DEFAULT constraints | `01_create_tables.sql` |
| Data validation checks | `11_validation_checks.sql` |

## Business Questions Answered
| # | Question |
|---|---|
| B1 | What are total revenue, orders, units, gross profit and margin? |
| B2 | How do monthly sales trend, and what is month-over-month growth? |
| B3 | Who are the top 10 customers? |
| B4 | What are the best-selling products? |
| B5 | Which categories earn the most revenue and profit? |
| B6 | Which cities generate the most sales? |
| B7 | What is the average order value, overall and by payment method? |
| B8 | Which customers have never ordered? |
| B9 | Which products have never been sold, and how much stock value is tied up? |
| B10 | Who are the top 3 customers in each city? |
| B11 | What share of customers are repeat buyers? |
| B12 | Which payment methods have the highest cancellation rate? |
| B13 | How much revenue does each loyalty tier contribute? |
| B14 | Do subscribers order more often or spend more per order? |
| B15 | How can customers be segmented by recency and frequency (RFM-lite)? |
| B16 | How many days pass between repeat orders? |
| B17 | Which products are most often bought together? |
| B18 | How does discount level affect revenue and margin? |
| B19 | Which fast-selling products are running low on stock? |

## Project Structure
```
BrewRoots_SQL_Project/
├── README.md
├── BrewRoots_Complete_Project.sql      <- everything in one file, correct order
├── sql/
│   ├── 00_create_database.sql
│   ├── 01_create_tables.sql
│   ├── 02_insert_sample_data.sql
│   ├── 03_views_and_indexes.sql
│   ├── 04_basic_queries.sql
│   ├── 05_aggregate_queries.sql
│   ├── 06_joins.sql
│   ├── 07_subqueries.sql
│   ├── 08_ctes_and_case.sql
│   ├── 09_window_functions.sql
│   ├── 10_business_analysis.sql
│   └── 11_validation_checks.sql
├── docs/
│   ├── schema_documentation.md
│   ├── github_description.md
│   ├── job_application_summary.md
│   └── github_upload_guide.md
└── expected_output/
    └── expected_output.md
```

## How to Run
**Option A: one file (fastest).** Open `BrewRoots_Complete_Project.sql` in SSMS and click **Execute** (F5). It creates the database `BrewRootsDB`, tables, data, views, indexes and runs every query. Results appear as multiple result tabs.

**Option B: file by file.** Run the scripts in `sql/` in numeric order (00 to 11). Scripts 03 must run before 04 to 11 because they use the views.

Requirements: SQL Server 2017+ (uses `CREATE OR ALTER VIEW`, `DATEFROMPARTS`) and permission to create a database. The free SQL Server Developer or Express edition works.

## Validation
1. Run `sql/11_validation_checks.sql`. Every row should show `PASS`.
2. Compare your results with `expected_output/expected_output.md` (for example total revenue should be **58,982.00** across **38** completed orders).
3. If any number differs, re-run `01_create_tables.sql` then `02_insert_sample_data.sql` (the table script drops and recreates tables, so it is safe to repeat).

## Sample Outputs
The tables below are reference results computed independently on the same data (see the testing note at the top). More are in [`expected_output/expected_output.md`](expected_output/expected_output.md).

**B1. Headline KPIs**

| TotalRevenue | CompletedOrders | UnitsSold | GrossProfit | GrossMarginPct |
|---|---|---|---|---|
| 58,982.00 | 38 | 143 | 21,372.00 | 36.23 |

**B5. Revenue by category**

| Category | Revenue | GrossProfit | PctOfRevenue |
|---|---|---|---|
| Tea | 24,489.00 | 8,839.00 | 41.52 |
| Coffee | 16,600.50 | 6,010.50 | 28.15 |
| Gift Sets | 6,642.50 | 2,382.50 | 11.26 |
| Accessories | 6,457.50 | 2,327.50 | 10.95 |
| Spices | 4,792.50 | 1,812.50 | 8.13 |

**B6. City-wise sales**

| City | ActiveCustomers | Orders | Revenue |
|---|---|---|---|
| Chennai | 4 | 9 | 19,377.00 |
| Kolkata | 3 | 6 | 11,973.50 |
| Pune | 3 | 6 | 7,896.00 |
| Mumbai | 2 | 6 | 6,988.50 |
| Delhi | 3 | 4 | 5,503.00 |
| Hyderabad | 3 | 4 | 4,424.00 |
| Bengaluru | 2 | 3 | 2,820.00 |

**B11. Repeat purchase rate**

| OneTimeCustomers | RepeatCustomers | BuyingCustomers | RepeatRatePct |
|---|---|---|---|
| 8 | 12 | 20 | 60.00 |

## Key Insights from the Sample Data
These come from synthetic data, so treat them as a demonstration of the analysis method, not real market findings.
- **Tea leads:** Tea contributes about 41.5% of revenue, followed by Coffee at 28.1%.
- **Concentration risk:** One customer (Surya Prakash, Chennai) accounts for about 21% of revenue, which makes Chennai the top city. Removing that one customer would change the city ranking.
- **Discounts cost margin:** Gross margin falls from about 39.8% on undiscounted lines to about 31.2% on lines discounted 6-15%.
- **Cancellations:** Credit-card orders have the highest cancellation rate (2 of 11 orders). The sample is small, so this is a prompt to investigate, not a conclusion.
- **Idle stock:** Four products were never ordered and hold roughly 240,370 of stock at cost.
- **Seasonality:** October is the peak month (11,138.00); August has no orders at all in the data.
- **Retention:** 60% of buying customers placed two or more orders.

## Key Learnings
- Defining business metrics once (in a view) prevents inconsistent numbers across reports.
- Filtering order status *before* aggregating is essential; including cancelled orders silently overstates revenue.
- LEFT JOIN plus `IS NULL` (or `NOT EXISTS`) is the reliable pattern for finding "things that never happened".
- Window functions (`ROW_NUMBER`, `LAG`, running `SUM`) replace awkward self-joins and make trend and ranking queries readable.
- A recursive calendar CTE is needed to show months with zero sales; a plain GROUP BY hides them.
- Small samples can mislead: one large customer can reshape city-level conclusions.
