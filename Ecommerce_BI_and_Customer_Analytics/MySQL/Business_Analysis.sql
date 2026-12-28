USE ecommerce;

-- 1. Total records in main tables
SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_products FROM products;
SELECT COUNT(*) AS total_sellers FROM sellers;
SELECT COUNT(*) AS total_order_items FROM orders_items;


-- 2. Order status distribution
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 3. Monthly orders
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(*) AS total_orders
FROM orders
GROUP BY month
ORDER BY month;


-- 4. Total product revenue
SELECT ROUND(SUM(price), 2) AS total_revenue
FROM orders_items;


-- 5. Total freight
SELECT ROUND(SUM(freight_value), 2) AS total_freight
FROM orders_items;


-- 6. Total payment value
SELECT ROUND(SUM(payment_value), 2) AS total_payments
FROM payments;


-- 7. Average order value
SELECT ROUND(SUM(price) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM orders_items;


-- 8. Average item price
SELECT ROUND(AVG(price), 2) AS average_item_price
FROM orders_items;


-- 9. Unique customers
SELECT COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;


-- 10. Revenue by product category
SELECT p.product_category_name,
       ROUND(SUM(oi.price), 2) AS revenue
FROM orders_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC;


-- 11. Top 10 products by revenue
SELECT product_id, ROUND(SUM(price), 2) AS revenue
FROM orders_items
GROUP BY product_id
ORDER BY revenue DESC
LIMIT 10;


-- 12. Top 10 sellers by revenue
SELECT seller_id, ROUND(SUM(price), 2) AS revenue
FROM orders_items
GROUP BY seller_id
ORDER BY revenue DESC
LIMIT 10;


-- 13. Payment method distribution
SELECT payment_type, COUNT(*) AS total_payments
FROM payments
GROUP BY payment_type
ORDER BY total_payments DESC;


-- 14. Average review score
SELECT ROUND(AVG(review_score), 2) AS average_review_score
FROM reviews;


-- 15. Review score distribution
SELECT review_score, COUNT(*) AS total_reviews
FROM reviews
GROUP BY review_score
ORDER BY review_score;


-- 16. Average delivery time in days
SELECT ROUND(AVG(DATEDIFF(
    order_delivered_customer_date,
    order_purchase_timestamp
)), 2) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered';


-- 17. Late deliveries
SELECT COUNT(*) AS late_deliveries
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date > order_estimated_delivery_date;


-- 18. Late delivery percentage
SELECT ROUND(
    100.0 * SUM(order_delivered_customer_date > order_estimated_delivery_date)
    / COUNT(*), 2
) AS late_delivery_percentage
FROM orders
WHERE order_status = 'delivered';


-- 19. Average freight per order
SELECT ROUND(AVG(total_freight), 2) AS average_freight
FROM (
    SELECT order_id, SUM(freight_value) AS total_freight
    FROM orders_items
    GROUP BY order_id
) AS freight;


-- 20. Revenue by customer state
SELECT c.customer_state,
       ROUND(SUM(oi.price), 2) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN orders_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;


-- 21. Monthly revenue
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
       ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN orders_items oi ON o.order_id = oi.order_id
GROUP BY month
ORDER BY month;


-- 22. Average review score by order status
SELECT o.order_status,
       ROUND(AVG(r.review_score), 2) AS average_score
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
GROUP BY o.order_status;


-- 23. Top 10 categories by number of orders
SELECT p.product_category_name,
       COUNT(DISTINCT oi.order_id) AS total_orders
FROM products p
JOIN orders_items oi ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY total_orders DESC
LIMIT 10;


-- 24. Average delivery days by state
SELECT c.customer_state,
       ROUND(AVG(DATEDIFF(
           o.order_delivered_customer_date,
           o.order_purchase_timestamp
       )), 2) AS average_delivery_days
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY average_delivery_days;


-- 25. Revenue growth month by month
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
           SUM(oi.price) AS revenue
    FROM orders o
    JOIN orders_items oi ON o.order_id = oi.order_id
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(
           revenue - LAG(revenue) OVER (ORDER BY month), 2
       ) AS revenue_change
FROM monthly_revenue;


-- 26. Cumulative monthly revenue
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
           SUM(oi.price) AS revenue
    FROM orders o
    JOIN orders_items oi ON o.order_id = oi.order_id
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS cumulative_revenue
FROM monthly_revenue;


-- 27. Seller ranking
SELECT seller_id,
       ROUND(SUM(price), 2) AS revenue,
       RANK() OVER (ORDER BY SUM(price) DESC) AS seller_rank
FROM orders_items
GROUP BY seller_id;


-- 28. Category revenue ranking
SELECT p.product_category_name,
       ROUND(SUM(oi.price), 2) AS revenue,
       RANK() OVER (ORDER BY SUM(oi.price) DESC) AS category_rank
FROM products p
JOIN orders_items oi ON p.product_id = oi.product_id
GROUP BY p.product_category_name;


-- 29. Average items per order
SELECT ROUND(COUNT(*) / COUNT(DISTINCT order_id), 2) AS average_items
FROM orders_items;


-- 30. Cancellation rate
SELECT ROUND(
    100.0 * SUM(order_status = 'canceled') / COUNT(*), 2
) AS cancellation_percentage
FROM orders;


-- 31. Revenue contribution by category
SELECT p.product_category_name,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(
           100.0 * SUM(oi.price) /
           (SELECT SUM(price) FROM orders_items), 2
       ) AS revenue_percentage
FROM products p
JOIN orders_items oi ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC;


-- 32. Average order value by state
SELECT c.customer_state,
       ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN orders_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY average_order_value DESC;