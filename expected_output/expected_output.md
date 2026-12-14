# Expected Output (reference)

**Read this first.** These results were **not captured from SQL Server**. They were computed
independently by loading the *same* sample data into a SQLite replica and running the same query
logic (T-SQL translated for SQLite). They are a reference for what you should see in SSMS.
Formatting (decimal places, column widths) may differ slightly in SSMS. If your numbers differ,
re-check that `02_insert_sample_data.sql` loaded fully (run `11_validation_checks.sql`).

Revenue = Quantity x UnitPrice x (1 - DiscountPct/100), Completed orders only.

## B1. Headline KPIs

| TotalRevenue | CompletedOrders | UnitsSold | GrossProfit | GrossMarginPct |
|---|---|---|---|---|
| 58,982.00 | 38 | 143 | 21,372.00 | 36.23 |

## B2. Monthly sales trend with MoM growth

| MonthStart | Orders | Revenue | MoMGrowthPct |
|---|---|---|---|
| 2026-01-01 | 2 | 1,407.50 | NULL |
| 2026-02-01 | 3 | 5,181.50 | 268.13 |
| 2026-03-01 | 3 | 3,387.00 | -34.63 |
| 2026-04-01 | 2 | 3,152.00 | -6.94 |
| 2026-05-01 | 5 | 9,038.00 | 186.74 |
| 2026-06-01 | 4 | 6,482.00 | -28.28 |
| 2026-07-01 | 5 | 6,756.00 | 4.23 |
| 2026-09-01 | 5 | 7,016.50 | 3.86 |
| 2026-10-01 | 6 | 11,138.00 | 58.74 |
| 2026-11-01 | 3 | 5,423.50 | -51.31 |

## B3. Top 10 customers by revenue

| CustomerName | City | LoyaltyTier | CompletedOrders | TotalRevenue |
|---|---|---|---|---|
| Surya Prakash | Chennai | Bronze | 4 | 12,561.00 |
| Soumya Banerjee | Kolkata | Gold | 2 | 5,427.50 |
| Debashis Roy | Kolkata | Silver | 3 | 5,020.00 |
| Aditya Joshi | Pune | Gold | 3 | 4,032.00 |
| Aarav Mehta | Mumbai | Gold | 3 | 3,783.00 |
| Rohan Desai | Mumbai | Gold | 3 | 3,205.50 |
| Lakshmi Narayanan | Chennai | Silver | 2 | 3,048.50 |
| Nikhil Deshmukh | Pune | Silver | 2 | 2,512.50 |
| Swathi Reddy | Hyderabad | Bronze | 2 | 2,399.50 |
| Vikram Singh | Delhi | Bronze | 2 | 2,182.00 |

## B4. Best-selling products (top 10)

| ProductName | Category | UnitsSold | Revenue |
|---|---|---|---|
| Masala Chai Blend 200g | Tea | 21 | 5,200.00 |
| Darjeeling First Flush Tea 100g | Tea | 18 | 7,290.00 |
| Coorg Arabica Beans 250g | Coffee | 17 | 8,086.00 |
| Nilgiri Green Tea 100g | Tea | 17 | 5,216.00 |
| South Indian Filter Coffee Powder 500g | Coffee | 12 | 5,616.00 |
| Kashmiri Kahwa 50g | Tea | 11 | 5,562.00 |
| Guntur Red Chilli Powder 250g | Spices | 9 | 1,225.00 |
| Assam CTC Strong Tea 250g | Tea | 6 | 1,221.00 |
| Brass Tumbler and Dabara Set | Accessories | 5 | 4,560.00 |
| Kashmiri Saffron 1g | Spices | 5 | 1,520.00 |

## B5. Revenue and profit by category

| Category | Revenue | GrossProfit | PctOfRevenue |
|---|---|---|---|
| Tea | 24,489.00 | 8,839.00 | 41.52 |
| Coffee | 16,600.50 | 6,010.50 | 28.15 |
| Gift Sets | 6,642.50 | 2,382.50 | 11.26 |
| Accessories | 6,457.50 | 2,327.50 | 10.95 |
| Spices | 4,792.50 | 1,812.50 | 8.13 |

## B6. City-wise sales

| City | ActiveCustomers | Orders | Revenue |
|---|---|---|---|
| Chennai | 4 | 9 | 19,377.00 |
| Kolkata | 3 | 6 | 11,973.50 |
| Pune | 3 | 6 | 7,896.00 |
| Mumbai | 2 | 6 | 6,988.50 |
| Delhi | 3 | 4 | 5,503.00 |
| Hyderabad | 3 | 4 | 4,424.00 |
| Bengaluru | 2 | 3 | 2,820.00 |

## B7. Average order value

| Segment | AOV |
|---|---|
| Debit Card | 1884.42 |
| All orders | 1552.16 |
| COD | 1538.33 |
| Credit Card | 1515.25 |
| UPI | 1500.00 |
| Net Banking | 823.50 |

## B8. Customers with no orders

| CustomerID | CustomerName | City | JoinDate | LoyaltyTier |
|---|---|---|---|---|
| 4 | Sneha Kulkarni | Mumbai | 2025-10-18 | Silver |
| 8 | Neha Kapoor | Delhi | 2025-06-07 | Silver |
| 24 | Isha Bhosale | Pune | 2025-02-21 | Silver |
| 28 | Amit Chatterjee | Kolkata | 2025-07-07 | Silver |

## B9. Products never sold

| ProductID | ProductName | Category | StockQty | StockValueAtCost |
|---|---|---|---|---|
| 19 | Festive Spice Hamper | Gift Sets | 106 | 121,900.00 |
| 22 | Ceramic Chai Mug Set of 2 | Accessories | 137 | 64,390.00 |
| 11 | Coffee Decoction Concentrate 200ml | Coffee | 144 | 28,800.00 |
| 6 | Tulsi Ginger Herbal Tea 100g | Tea | 158 | 25,280.00 |

## B10. Top 3 customers per city

| City | CityRankNo | CustomerName | Revenue |
|---|---|---|---|
| Bengaluru | 1 | Meera Krishnan | 1,590.00 |
| Bengaluru | 2 | Divya Iyer | 1,230.00 |
| Chennai | 1 | Surya Prakash | 12,561.00 |
| Chennai | 2 | Lakshmi Narayanan | 3,048.50 |
| Chennai | 3 | Harini Ravi | 2,046.00 |
| Delhi | 1 | Vikram Singh | 2,182.00 |
| Delhi | 2 | Ananya Gupta | 1,756.00 |
| Delhi | 3 | Karan Malhotra | 1,565.00 |
| Hyderabad | 1 | Swathi Reddy | 2,399.50 |
| Hyderabad | 2 | Imran Khan | 1,416.50 |
| Hyderabad | 3 | Sai Teja | 608.00 |
| Kolkata | 1 | Soumya Banerjee | 5,427.50 |
| Kolkata | 2 | Debashis Roy | 5,020.00 |
| Kolkata | 3 | Ritika Sen | 1,526.00 |
| Mumbai | 1 | Aarav Mehta | 3,783.00 |
| Mumbai | 2 | Rohan Desai | 3,205.50 |
| Pune | 1 | Aditya Joshi | 4,032.00 |
| Pune | 2 | Nikhil Deshmukh | 2,512.50 |
| Pune | 3 | Shruti Patil | 1,351.50 |

## B11. Repeat purchase rate

| OneTimeCustomers | RepeatCustomers | BuyingCustomers | RepeatRatePct |
|---|---|---|---|
| 8 | 12 | 20 | 60.00 |

## B12. Cancellation rate by payment method

| PaymentMethod | TotalOrders | CancelledOrders | CancelRatePct |
|---|---|---|---|
| Credit Card | 11 | 2 | 18.18 |
| COD | 7 | 1 | 14.29 |
| UPI | 20 | 2 | 10.00 |
| Debit Card | 6 | 0 | 0.00 |
| Net Banking | 1 | 0 | 0.00 |

## B13. Loyalty tier contribution

| LoyaltyTier | BuyingCustomers | Revenue | RevenuePerCustomer |
|---|---|---|---|
| Gold | 8 | 21,545.50 | 2693.19 |
| Silver | 8 | 19,064.00 | 2383.00 |
| Bronze | 4 | 18,372.50 | 4593.13 |

## B14. Subscribers vs non-subscribers

| Segment | BuyingCustomers | Orders | OrdersPerCustomer | AOV |
|---|---|---|---|---|
| Non-subscriber | 13 | 24 | 1.85 | 1656.40 |
| Subscriber | 7 | 14 | 2.00 | 1373.46 |

## B17. Market basket (top 10 product pairs)

| ProductA | ProductB | TimesTogether |
|---|---|---|
| Darjeeling First Flush Tea 100g | Masala Chai Blend 200g | 5 |
| Masala Chai Blend 200g | Kashmiri Kahwa 50g | 4 |
| Nilgiri Green Tea 100g | South Indian Filter Coffee Powder 500g | 4 |
| Nilgiri Green Tea 100g | Coorg Arabica Beans 250g | 3 |
| Coorg Arabica Beans 250g | Guntur Red Chilli Powder 250g | 2 |
| Coorg Arabica Beans 250g | Kashmiri Saffron 1g | 2 |
| Coorg Arabica Beans 250g | South Indian Filter Coffee Powder 500g | 2 |
| Darjeeling First Flush Tea 100g | Kashmiri Kahwa 50g | 2 |
| Darjeeling First Flush Tea 100g | South Indian Filter Coffee Powder 500g | 2 |
| Guntur Red Chilli Powder 250g | Chai Lover Gift Box | 2 |

## B18. Discount impact

| DiscountBand | OrderLines | UnitsSold | Revenue | GrossMarginPct |
|---|---|---|---|---|
| 0%  (no discount) | 39 | 56 | 24,460.00 | 39.78 |
| 1-5% | 21 | 39 | 16,625.00 | 36.42 |
| 6-15% | 30 | 48 | 17,897.00 | 31.22 |

## C5. Calendar CTE: all 2026 months incl. zero-sales months

| MonthStart | Orders | Revenue |
|---|---|---|
| 2026-01-01 | 2 | 1,407.50 |
| 2026-02-01 | 3 | 5,181.50 |
| 2026-03-01 | 3 | 3,387.00 |
| 2026-04-01 | 2 | 3,152.00 |
| 2026-05-01 | 5 | 9,038.00 |
| 2026-06-01 | 4 | 6,482.00 |
| 2026-07-01 | 5 | 6,756.00 |
| 2026-08-01 | 0 | 0 |
| 2026-09-01 | 5 | 7,016.50 |
| 2026-10-01 | 6 | 11,138.00 |
| 2026-11-01 | 3 | 5,423.50 |
| 2026-12-01 | 0 | 0 |

## W3. Running total of monthly revenue

| MonthStart | Revenue | RunningRevenue |
|---|---|---|
| 2026-01-01 | 1,407.50 | 1,407.50 |
| 2026-02-01 | 5,181.50 | 6,589.00 |
| 2026-03-01 | 3,387.00 | 9,976.00 |
| 2026-04-01 | 3,152.00 | 13,128.00 |
| 2026-05-01 | 9,038.00 | 22,166.00 |
| 2026-06-01 | 6,482.00 | 28,648.00 |
| 2026-07-01 | 6,756.00 | 35,404.00 |
| 2026-09-01 | 7,016.50 | 42,420.50 |
| 2026-10-01 | 11,138.00 | 53,558.50 |
| 2026-11-01 | 5,423.50 | 58,982.00 |

