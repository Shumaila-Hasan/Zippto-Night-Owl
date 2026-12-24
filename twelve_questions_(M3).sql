SELECT * FROM customers
SELECT * FROM experiment_assignment
SELECT * FROM  refunds   
SELECT * FROM stores  
SELECT * FROM  riders     
SELECT * FROM rider_cost_by_hour  
SELECT * FROM  orders_clean
SELECT * FROM orders_raw   

-- The 12 business questions 

--1. How many delivered orders are there after cleaning (all 16 weeks)? 
SELECT COUNT(*) as total_delivered_orders 
FROM orders_clean
WHERE status = 'DELIVERED';


--2. Net GMV (GMV minus refunds) by city since launch, ranked.
SELECT city,
ROUND(SUM(gmv - refund_amount)::numeric, 2) AS net_gmv,
RANK() OVER (ORDER BY SUM(gmv - refund_amount) DESC) AS rn
FROM orders_clean   
WHERE since_launch
GROUP BY city
ORDER BY rn;


--3. Share of orders since launch that are night orders (%)
SELECT
ROUND(100.0 * SUM(CASE WHEN is_night = true THEN 1 ELSE 0 END) / COUNT(*), 2) AS night_share_pct
FROM orders_clean
WHERE since_launch = true;



--4. Average order value (GMV) of night and of day orders since launch.
SELECT
CASE WHEN is_night = true THEN 'night' ELSE 'day' END AS order_type,
COUNT(*) AS orders,
ROUND(AVG(gmv)::numeric, 2) AS avg_order_value
FROM orders_clean
WHERE since_launch = true
GROUP BY CASE WHEN is_night = true THEN 'night' ELSE 'day' END;


-- 5.On-time % (delivered within the promised minutes), night vs day, since launch
SELECT
CASE WHEN is_night = true THEN 'night' ELSE 'day' END AS order_type,
COUNT(*) AS orders,
SUM(CASE WHEN delivered_minutes <= promised_minutes THEN 1 ELSE 0 END) AS on_time_orders,
ROUND(100.0 * SUM(CASE WHEN delivered_minutes <= promised_minutes THEN 1 ELSE 0 END)/ COUNT(*), 2) 
AS on_time_pct
FROM orders_clean
WHERE since_launch = true
GROUP BY CASE WHEN is_night = true THEN 'night' ELSE 'day' END;


--6. Contribution margin per order for night and day orders since launch 
--(net revenue after discounts, minus rider, packaging and night store cost, including store-nights
--with no orders).
WITH store_cost AS (
  
    SELECT 2300.0 * 56 * COUNT(*) AS total_night_store_cost
    FROM stores
    WHERE night_enabled = true
),

orders_costed AS (

    SELECT
        CASE WHEN o.is_night = true THEN 'night' ELSE 'day' END AS order_type,
        0.22 * (o.gmv - o.discount) + o.delivery_fee AS net_revenue,
        r.rider_cost_per_order AS rider_cost,
        7.0 AS packaging_cost
    FROM orders_clean o
    JOIN rider_cost_by_hour r ON r.hour = o.hour_ist
    WHERE o.since_launch = true
	
)
SELECT
    c.order_type,
    COUNT(*) AS orders,
    ROUND(SUM(c.net_revenue)::numeric, 0) AS net_revenue,
    ROUND(SUM(c.rider_cost)::numeric, 0) AS rider_cost,
    ROUND(SUM(c.packaging_cost)::numeric, 0) AS packaging_cost,
    CASE WHEN c.order_type = 'night' THEN s.total_night_store_cost ELSE 0 END AS store_cost,
    ROUND(((SUM(c.net_revenue - c.rider_cost - c.packaging_cost)
        - CASE WHEN c.order_type = 'night' THEN s.total_night_store_cost ELSE 0 END)
        / COUNT(*))::numeric, 2) AS margin_per_order
FROM orders_costed c
CROSS JOIN store_cost s
GROUP BY c.order_type, s.total_night_store_cost
ORDER BY c.order_type DESC;


-- 7. Which city has the most negative contribution margin per night order?
WITH store_cost AS (
   
    SELECT city, COUNT(*) AS night_stores, 2300.0 * 56 * COUNT(*) AS city_store_cost
    FROM stores
    WHERE night_enabled = true
    GROUP BY city
),

night_orders AS (
    SELECT
        o.city,
        0.22 * (o.gmv - o.discount) + o.delivery_fee AS net_revenue,
        r.rider_cost_per_order AS rider_cost,
        7.0 AS packaging_cost
    FROM orders_clean o
    JOIN rider_cost_by_hour r ON r.hour = o.hour_ist
    WHERE o.since_launch = true
    AND o.is_night = true
)
SELECT
    n.city,
    s.night_stores,
    COUNT(*) AS night_orders,
    ROUND(SUM(n.net_revenue - n.rider_cost - n.packaging_cost)::numeric, 0) AS margin_before_store_cost,
    s.city_store_cost AS store_cost,
    ROUND(((SUM(n.net_revenue - n.rider_cost - n.packaging_cost) - s.city_store_cost)
          / COUNT(*))::numeric, 2) AS margin_per_night_order
FROM night_orders n
JOIN store_cost s ON s.city = n.city
GROUP BY n.city, s.night_stores, s.city_store_cost
ORDER BY margin_per_night_order;


-- 8. Night repeat rate: of customers with a night order since launch,
--    what % placed 2 or more night orders?
WITH night_customers AS (
    SELECT customer_id, COUNT(*) AS night_orders
    FROM orders_clean
    WHERE since_launch = true
    AND is_night = true
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS night_customers,
    SUM(CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS night_repeat_pct
FROM night_customers;



-- 9. Refund rate (refunded GMV as % of GMV), night vs day, since launch
SELECT
    CASE WHEN is_night = true THEN 'night' ELSE 'day' END AS order_type,
    COUNT(*) AS orders,
    SUM(CASE WHEN refund_amount > 0 THEN 1 ELSE 0 END) AS refunded_orders,
    ROUND(SUM(gmv)::numeric, 0) AS gmv,
    ROUND(SUM(refund_amount)::numeric, 0) AS refunded_gmv,
    ROUND((100 * SUM(refund_amount) / SUM(gmv))::numeric, 2) AS refund_rate_pct
FROM orders_clean
WHERE since_launch = true
GROUP BY CASE WHEN is_night = true THEN 'night' ELSE 'day' END
ORDER BY order_type DESC;


-- 10. How many duplicate order rows did you remove?
SELECT
COUNT(*) AS raw_rows,
COUNT(DISTINCT order_id) AS unique_order_ids,
COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows_removed
FROM orders_raw;



-- 11. How many raw rows have timestamps in UTC?
SELECT COUNT(*) AS utc_rows
FROM orders_raw
WHERE created_at LIKE '%Z';


-- 12. Night orders per assigned user (free delivery vs control) since launch, and % lift
WITH night_orders AS (
    SELECT customer_id, COUNT(*) AS night_orders
    FROM orders_clean
    WHERE since_launch = true
    AND is_night = true
    GROUP BY customer_id
),
per_group AS (
    SELECT
    e.experiment_group,
    COUNT(*) AS assigned_users,
    SUM(COALESCE(n.night_orders, 0)) AS night_orders,
    SUM(COALESCE(n.night_orders, 0))::numeric / COUNT(*) AS orders_per_user
    FROM experiment_assignment e
    LEFT JOIN night_orders n ON n.customer_id = e.customer_id
    GROUP BY e.experiment_group
)
SELECT
    f.assigned_users AS free_users,
    c.assigned_users AS control_users,
    f.night_orders AS free_night_orders,
    c.night_orders AS control_night_orders,
    ROUND(f.orders_per_user, 4) AS free_per_user,
    ROUND(c.orders_per_user, 4) AS control_per_user,
    ROUND(100 * (f.orders_per_user / c.orders_per_user - 1), 2) AS lift_pct
FROM per_group f
CROSS JOIN per_group c
WHERE f.experiment_group = 'free_delivery'
  AND c.experiment_group = 'control';