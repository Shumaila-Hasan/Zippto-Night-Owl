# Zippto-Night-Owl

### Q1: Delivered orders after cleaning
**Answer: 316,981**

<details><summary>Show query</summary>

```sql
SELECT COUNT(*) AS total_delivered_orders
FROM orders_clean
WHERE status = 'DELIVERED';
```
</details>




# M3: The 12 business questions

| # | Question | Answer | Query |
|---|---|---|---|
| 1 | Delivered orders after cleaning (all 16 weeks) | **316,981** | [Q1](sql/m3_queries.sql) |
| 2 | Net GMV by city since launch, ranked | 1. Bengaluru ₹3,21,23,771.74 · 2. Mumbai ₹2,91,64,027.49 · 3. Gurugram ₹1,70,17,372.66 · 4. Hyderabad ₹1,68,15,852.52 | [Q2](sql/m3_queries.sql) |
| 3 | Night share of orders since launch | **16.89%** | [Q3](sql/m3_queries.sql) |
| 4 | Average order value, night / day | **₹475.08 / ₹575.30** | [Q4](sql/m3_queries.sql) |
| 5 | On-time %, night / day | **80.31% / 66.58%** | [Q5](sql/m3_queries.sql) |
| 6 | Margin per order, night / day | **−₹21.52 / +₹97.17** | [Q6](sql/m3_queries.sql) |
| 7 | City with the most negative night margin | **Hyderabad (−₹52.14)** | [Q7](sql/m3_queries.sql) |
| 8 | Night repeat rate | **85.72%** (7,687 of 8,968) | [Q8](sql/m3_queries.sql) |
| 9 | Refund rate, night / day | **2.72% / 1.81%** | [Q9](sql/m3_queries.sql) |
| 10 | Duplicate rows removed | **3,702** | [Q10](sql/m3_queries.sql) |
| 11 | Raw rows with UTC timestamps | **102,224** | [Q11](sql/m3_queries.sql) |
| 12 | Night orders per user, free vs control, lift | **0.7467 vs 0.6501, lift 14.86%** | [Q12](sql/m3_queries.sql) |



zippto-night-owl/
├── README.md                  (what the project is, how to run it, links to the report and dashboard)
├── answers.md                 (the table above)
├── sql/m3_queries.sql         (all 12 queries, each with its answer as a comment)
├── notebooks/                 (cleaning and analysis notebooks)
└── outputs/                   (cleaning_log.csv, m2_buildup.csv, and similar)
