
-- =====================================================
-- PROJECT: E-Commerce Sales Analysis Using SQL
-- DATASET: Brazilian E-Commerce Public Dataset (Olist)
-- TOOL: SQLite
-- =====================================================


-- 1. DISPLAY FIRST 10 CUSTOMERS
SELECT *
FROM customers
LIMIT 10;


-- 2. COUNT TOTAL CUSTOMERS
SELECT COUNT(*) AS total_customers
FROM customers;


-- 3. FILTER CUSTOMERS BY STATE
SELECT *
FROM customers
WHERE customer_state = 'SP'
LIMIT 10;


-- 4. SORT CUSTOMERS BY CITY
SELECT *
FROM customers
ORDER BY customer_city ASC
LIMIT 15;


-- 5. ORDER STATUS ANALYSIS
SELECT order_status,
       COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 6. REVENUE BY PAYMENT TYPE
SELECT payment_type,
       ROUND(SUM(payment_value), 2) AS total_revenue
FROM order_payments
GROUP BY payment_type
ORDER BY total_revenue DESC;


-- 7. FILTER REVENUE USING HAVING
SELECT payment_type,
       SUM(payment_value) AS total_revenue
FROM order_payments
GROUP BY payment_type
HAVING SUM(payment_value) > 100000
ORDER BY total_revenue DESC;


-- 8. INNER JOIN: ORDERS BY CITY
SELECT c.customer_city,
       COUNT(o.order_id) AS total_orders
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_city
ORDER BY total_orders DESC
LIMIT 10;


-- 9. LEFT JOIN: TOP SELLERS
SELECT s.seller_id,
       COUNT(oi.order_id) AS total_items_sold
FROM sellers s
LEFT JOIN order_items oi
ON s.seller_id = oi.seller_id
GROUP BY s.seller_id
ORDER BY total_items_sold DESC
LIMIT 10;


-- 10. RIGHT JOIN: ORDERS AND PAYMENTS
SELECT o.order_id,
       o.order_status,
       p.payment_type,
       p.payment_value
FROM order_payments p
RIGHT JOIN orders o
ON p.order_id = o.order_id
LIMIT 15;


-- 11. SUBQUERY: CUSTOMERS SPENDING ABOVE AVERAGE
SELECT c.customer_unique_id,
       SUM(oi.price) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id
HAVING SUM(oi.price) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(oi2.price) AS customer_total
        FROM customers c2
        JOIN orders o2
        ON c2.customer_id = o2.customer_id
        JOIN order_items oi2
        ON o2.order_id = oi2.order_id
        GROUP BY c2.customer_unique_id
    ) AS customer_spending
)
ORDER BY total_spent DESC
LIMIT 10;


-- 12. CREATE VIEW: CATEGORY SALES
DROP VIEW IF EXISTS category_sales;

CREATE VIEW category_sales AS
SELECT COALESCE(t.product_category_name_english,
                p.product_category_name) AS category,
       COUNT(oi.order_id) AS total_orders,
       ROUND(SUM(oi.price), 2) AS total_sales
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
LEFT JOIN category_translation t
ON p.product_category_name = t.product_category_name
GROUP BY category;


-- 13. VIEW CATEGORY SALES RESULTS
SELECT *
FROM category_sales
ORDER BY total_sales DESC
LIMIT 10;


-- 14. CREATE INDEX FOR QUERY OPTIMIZATION
CREATE INDEX IF NOT EXISTS idx_orders_customer_id
ON orders(customer_id);


-- 15. VERIFY INDEX
PRAGMA index_list('orders');


-- 16. MONTHLY REVENUE ANALYSIS

SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS month,
    ROUND(SUM(p.payment_value), 2) AS monthly_revenue
FROM orders o
JOIN order_payments p
ON o.order_id = p.order_id
GROUP BY month
ORDER BY month;

-- 17. TOP 10 BEST-SELLING PRODUCTS

SELECT
    p.product_id,
    COUNT(oi.order_id) AS units_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id
ORDER BY units_sold DESC
LIMIT 10;


-- 18. TOP 10 REVENUE-GENERATING CITIES

SELECT
    c.customer_city,
    ROUND(SUM(p.payment_value), 2) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_city
ORDER BY total_revenue DESC
LIMIT 10;


-- 19. CUSTOMER PAYMENT PREFERENCES

SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(AVG(payment_value), 2) AS average_payment,
    ROUND(SUM(payment_value), 2) AS total_revenue
FROM order_payments
GROUP BY payment_type
ORDER BY total_transactions DESC;


-- 20. ORDER DELIVERY PERFORMANCE

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        AVG(
            julianday(order_delivered_customer_date) -
            julianday(order_purchase_timestamp)
        ), 2
    ) AS avg_delivery_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY order_status
ORDER BY avg_delivery_days DESC;