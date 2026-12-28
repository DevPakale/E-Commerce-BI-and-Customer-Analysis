USE ecommerce;

-- 1. Total customer records
SELECT COUNT(*) AS customer_records
FROM customers;


-- 2. Total unique customers
SELECT COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;


-- 3. Repeat customers
SELECT c.customer_unique_id,
       COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;


-- 4. Top 10 customers by orders
SELECT c.customer_unique_id,
       COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC
LIMIT 10;


-- 5. Repeat customer percentage
SELECT ROUND(
    100.0 * SUM(total_orders > 1) / COUNT(*), 2
) AS repeat_customer_percentage
FROM (
    SELECT c.customer_unique_id,
           COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_orders;


-- 6. Customer purchase frequency
SELECT total_orders, COUNT(*) AS total_customers
FROM (
    SELECT c.customer_unique_id,
           COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_orders
GROUP BY total_orders
ORDER BY total_orders;


-- 7. Top 10 customers by revenue
SELECT c.customer_unique_id,
       ROUND(SUM(oi.price), 2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN orders_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_revenue DESC
LIMIT 10;


-- 8. Customer RFM analysis
WITH customer_rfm AS (
    SELECT c.customer_unique_id,
           DATEDIFF(
               (SELECT MAX(order_purchase_timestamp)
                FROM orders
                WHERE order_status = 'delivered'),
               MAX(o.order_purchase_timestamp)
           ) AS recency,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN orders_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT *
FROM customer_rfm;


-- 9. RFM scoring
WITH customer_rfm AS (
    SELECT c.customer_unique_id,
           DATEDIFF(
               (SELECT MAX(order_purchase_timestamp)
                FROM orders
                WHERE order_status = 'delivered'),
               MAX(o.order_purchase_timestamp)
           ) AS recency,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN orders_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
           NTILE(5) OVER (ORDER BY frequency) AS f_score,
           NTILE(5) OVER (ORDER BY monetary) AS m_score
    FROM customer_rfm
)
SELECT *
FROM rfm_scores;


-- 10. Customer segments
WITH customer_rfm AS (
    SELECT c.customer_unique_id,
           DATEDIFF(
               (SELECT MAX(order_purchase_timestamp)
                FROM orders
                WHERE order_status = 'delivered'),
               MAX(o.order_purchase_timestamp)
           ) AS recency,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN orders_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scores AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency DESC) AS r,
           NTILE(5) OVER (ORDER BY frequency) AS f,
           NTILE(5) OVER (ORDER BY monetary) AS m
    FROM customer_rfm
)
SELECT customer_unique_id,
       CASE
           WHEN r >= 4 AND f >= 4 AND m >= 4 THEN 'Champions'
           WHEN f >= 4 THEN 'Loyal Customers'
           WHEN m = 5 THEN 'Big Spenders'
           WHEN r = 5 THEN 'Recent Customers'
           WHEN r <= 2 THEN 'At Risk'
           ELSE 'Others'
       END AS customer_segment
FROM scores;


-- 11. Customer segment summary
WITH customer_rfm AS (
    SELECT c.customer_unique_id,
           DATEDIFF(
               (SELECT MAX(order_purchase_timestamp)
                FROM orders
                WHERE order_status = 'delivered'),
               MAX(o.order_purchase_timestamp)
           ) AS recency,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN orders_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scores AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency DESC) AS r,
           NTILE(5) OVER (ORDER BY frequency) AS f,
           NTILE(5) OVER (ORDER BY monetary) AS m
    FROM customer_rfm
),
segments AS (
    SELECT *,
           CASE
               WHEN r >= 4 AND f >= 4 AND m >= 4 THEN 'Champions'
               WHEN f >= 4 THEN 'Loyal Customers'
               WHEN m = 5 THEN 'Big Spenders'
               WHEN r = 5 THEN 'Recent Customers'
               WHEN r <= 2 THEN 'At Risk'
               ELSE 'Others'
           END AS customer_segment
    FROM scores
)
SELECT customer_segment,
       COUNT(*) AS total_customers,
       ROUND(AVG(monetary), 2) AS average_revenue,
       ROUND(SUM(monetary), 2) AS total_revenue
FROM segments
GROUP BY customer_segment
ORDER BY total_customers DESC;


-- 12. New customers by month
SELECT DATE_FORMAT(MIN(o.order_purchase_timestamp), '%Y-%m') AS first_order_month,
       COUNT(*) AS new_customers
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY first_order_month;


-- 13. Customer lifetime revenue
SELECT c.customer_unique_id,
       ROUND(SUM(oi.price), 2) AS lifetime_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN orders_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY lifetime_revenue DESC;


-- 14. Average historical customer value
SELECT ROUND(AVG(customer_revenue), 2) AS average_customer_value
FROM (
    SELECT c.customer_unique_id,
           SUM(oi.price) AS customer_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN orders_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS customer_value;


-- 15. Customer cohort analysis
WITH first_purchase AS (
    SELECT c.customer_unique_id,
           MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')) AS cohort_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
monthly_activity AS (
    SELECT DISTINCT c.customer_unique_id,
           DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS activity_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT f.cohort_month,
       a.activity_month,
       COUNT(DISTINCT a.customer_unique_id) AS active_customers
FROM first_purchase f
JOIN monthly_activity a
ON f.customer_unique_id = a.customer_unique_id
GROUP BY f.cohort_month, a.activity_month
ORDER BY f.cohort_month, a.activity_month;


-- 16. Customer retention by cohort
WITH first_purchase AS (
    SELECT c.customer_unique_id,
           MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')) AS cohort_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
monthly_activity AS (
    SELECT DISTINCT c.customer_unique_id,
           DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS activity_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT f.cohort_month,
       PERIOD_DIFF(
           REPLACE(a.activity_month, '-', ''),
           REPLACE(f.cohort_month, '-', '')
       ) AS month_number,
       COUNT(DISTINCT a.customer_unique_id) AS active_customers
FROM first_purchase f
JOIN monthly_activity a
ON f.customer_unique_id = a.customer_unique_id
GROUP BY f.cohort_month, month_number
ORDER BY f.cohort_month, month_number;