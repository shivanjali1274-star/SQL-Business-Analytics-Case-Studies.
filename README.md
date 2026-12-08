# SQL Business Analytics Case Studies (PostgreSQL)

A collection of end-to-end SQL analytical case studies solving real-world operational, revenue, and customer-journey problems across **Aviation Operations** and **Multi-Store Retail**.

## Repository Structure
* `airline_operations_analysis.sql` — Multi-table relational analysis across an **8-table airline schema** (`bookings`, `tickets`, `ticket_flights`, `flights`, `airports_data`, `aircrafts_data`, `seats`, `boarding_passes`).
* `bike_store_retail_analysis.sql` — Store-level inventory, product performance, and quarterly revenue ranking across a **retail bike-sharing schema** (`stores`, `orders`, `order_items`, `products`, `stocks`).

## Key SQL Techniques Demonstrated
* **Multi-Table Joins & Relational Tracing:** `INNER JOIN` and `LEFT JOIN` across normalized 8-table and 5-table schemas.
* **Common Table Expressions (CTEs):** Modularizing multi-step aggregations for readability and maintainability.
* **Window Functions:** `RANK()` and `DENSE_RANK()` with `PARTITION BY` for store-level product rankings, quarterly revenue leaderboards, and airport departure rankings.
* **Subqueries & Null Handling:** `DISTINCT`, `NOT IN`, and `IS NULL` filtering to isolate drop-off anomalies.
* **Date & String Formatting:** `TO_CHAR()` for standardizing timestamps (`YYYY-MM-DD`) and extracting quarterly periods (`YYYY-Q`).

## Key Analytical Findings
1. **Check-In Drop-Off Audit (Airline DB):** Isolated **251 issued tickets** lacking corresponding boarding passes, highlighting potential no-shows or ticketing reconciliation gaps.
2. **Airport Departure Hub Ranking (Airline DB):** Ranked departure hubs by total scheduled flight volume using window functions to identify primary network bottlenecks.
3. **Store-Level Product Demand (Retail DB):** Identified top-selling products per store using `DENSE_RANK()` to handle sales volume ties accurately (e.g., Baldwin Bikes tied at 51 units; Rowlett Bikes led at 53 units).
4. **Quarterly Store Revenue Performance (Retail DB):** Computed net sales after discounts (`quantity * list_price * (1 - discount)`) and ranked store performance quarter-over-quarter.
