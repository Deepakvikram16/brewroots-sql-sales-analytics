# How I Applied SQL in This Personal Project (about 300 words)

For my personal portfolio project, BrewRoots, I designed and built a SQL Server database for a fictional online tea and coffee brand, then used T-SQL to answer business questions about sales and customers. It is a self-directed project, not work done for an employer, and all data is synthetic.

I started with relational design: four normalised tables (Customers, Products, Orders, OrderDetails) with primary keys, foreign keys, and CHECK, UNIQUE and DEFAULT constraints to protect data quality. I wrote a sample dataset of 28 customers, 22 products, 45 orders and 108 order lines, and deliberately included edge cases such as customers who never ordered, unsold products, and cancelled and pending orders.

A key decision was to define revenue once. I created views so that revenue is always quantity times price after discount, counting only completed orders. Every report reads from those views, which keeps the numbers consistent.

I then wrote 19 business analysis queries. They cover total revenue, monthly trends with month-over-month growth, top customers, best-selling products, category and city performance, average order value, repeat purchase rate and cancellation rates. I used joins, subqueries, CTEs (including a recursive calendar to show zero-sales months) and CASE statements. Window functions such as ROW_NUMBER, RANK, LAG and running totals with PARTITION BY helped me rank the top three customers per city and track cumulative revenue. I also built a market-basket query to find products bought together.

For performance, I added nonclustered indexes with included columns that match the join and filter patterns. I also wrote validation queries that check row counts, orphan records and revenue consistency.

The project strengthened my skills in schema design, analytical thinking and writing readable, commented SQL. It also taught me to question results, for example noticing how a single large customer can distort city-level conclusions in a small dataset.
