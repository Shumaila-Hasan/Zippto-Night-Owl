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
