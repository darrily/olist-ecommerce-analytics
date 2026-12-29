/* ============================================================================
   PROJECT: Brazilian E-Commerce Analytics (Olist Marketplace)
   RDBMS:   MySQL 8.0+
   SCOPE:   Schema Definition, Data Quality Audit, Commercial Performance, 
            Logistics & CSAT Analysis, MoM Trends, and RFM Segmentation.
   ============================================================================ */

-- ============================================================================
-- SECTION 1. DATABASE & SCHEMA DEFINITION (DDL)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS olist_ecommerce
    DEFAULT CHARACTER SET utf8mb4;
    
USE olist_ecommerce;

-- Customer dimension table
CREATE TABLE IF NOT EXISTS customers (
	customer_id VARCHAR(50) NOT NULL,
    customer_unique_id VARCHAR(50) NOT NULL,
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(2),
    PRIMARY KEY (customer_id)
);

-- Order line items table
CREATE TABLE IF NOT EXISTS order_items (
	order_id VARCHAR(50) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10, 2) NOT NULL,
    freight_value DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);

-- Payment transactions table
CREATE TABLE IF NOT EXISTS order_payments (
	order_id VARCHAR(50) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(30) NOT NULL,
    payment_installments INT NOT NULL,
    payment_value DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);

-- Customer reviews and satisfaction ratings
CREATE TABLE IF NOT EXISTS order_reviews (
	review_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,
    PRIMARY KEY (review_id, order_id)
);

-- Orders lifecycle and fulfillment milestones
CREATE TABLE IF NOT EXISTS orders (
  order_id VARCHAR(50) NOT NULL,
  customer_id VARCHAR(50) NOT NULL,
  order_status VARCHAR(30),
  order_purchase_timestamp DATETIME,
  order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME,
  order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME,
  PRIMARY KEY (order_id)
);

-- Products catalog
CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR(50) NOT NULL,
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,
    PRIMARY KEY (product_id)
);

-- Sellers directory
CREATE TABLE IF NOT EXISTS sellers (
    seller_id VARCHAR(50) NOT NULL,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(5),
    PRIMARY KEY (seller_id)
);

-- Category translation dictionary (Portuguese to English)
CREATE TABLE IF NOT EXISTS product_category_name_translation (
    product_category_name VARCHAR(100) NOT NULL,
    product_category_name_english VARCHAR(100) NOT NULL,
    PRIMARY KEY (product_category_name)
);


-- ============================================================================
-- SECTION 2. DATA QUALITY AUDIT & INTEGRITY CHECKS
-- ============================================================================

-- Row count verification across all imported entities
SELECT 'customers' AS table_name, COUNT(*) AS total_rows 
FROM customers
UNION ALL
SELECT 'order_items', COUNT(*) 
FROM orders
UNION ALL
SELECT 'order_payments', COUNT(*) 
FROM order_items
UNION ALL
SELECT 'order_reviews', COUNT(*) 
FROM order_payments
UNION ALL
SELECT 'orders', COUNT(*) 
FROM order_reviews
UNION ALL
SELECT 'product_category_name_translation', COUNT(*) 
FROM products
UNION ALL
SELECT 'product', COUNT(*) 
FROM sellers
UNION ALL
SELECT 'sellers', COUNT(*) 
FROM product_category_name_translation;

SELECT * 
FROM orders 
LIMIT 5;

SELECT * 
FROM customers 
LIMIT 5;

-- Customer ID architecture: distinguishing order sessions from unique individuals
SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- Top customers by order frequency (repeat purchase behavior)
SELECT customer_unique_id, COUNT(customer_id) AS orders_count
FROM customers
GROUP BY customer_unique_id
ORDER BY orders_count DESC
LIMIT 10;

-- Fulfillment funnel: distribution of order statuses
SELECT 
	order_status,
    COUNT(order_id) AS total_orders,
    ROUND(COUNT(order_id) / SUM(COUNT(order_id)) OVER() * 100, 2) AS percentage_share
FROM orders   
GROUP BY order_status
ORDER BY total_orders DESC;

-- Timestamp range audit and detection of unrecorded delivery dates
SELECT 
	MIN(order_purchase_timestamp) AS min_order_purchase_timestamp,
    MAX(order_purchase_timestamp) AS max_order_purchase_timestamp,
	SUM(CASE 
		WHEN order_delivered_customer_date IS NULL 
        THEN 1 ELSE 0 
        END) AS missing_delivery_dates
FROM orders;

-- ============================================================================
-- SECTION 3. FINANCIAL RECONCILIATION & PAYMENT PERFORMANCE
-- ============================================================================

-- Cart-side gross value (item revenue + shipping fees)
SELECT 
	SUM(price) AS total_items_value,
	SUM(freight_value) AS total_freight_value,
    SUM(price + freight_value) AS total_order_cost
FROM order_items;

-- Gateway-side collected revenue
SELECT SUM(payment_value) AS total_payments
FROM order_payments;

-- Breakdown by payment method: volume, total revenue, and average transaction size
SELECT 
	payment_type,
	COUNT(*) AS total_transactions,
	SUM(payment_value) AS total_amount,
    ROUND(AVG(payment_value),2) AS avg_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_amount DESC;

-- Installment analysis: evaluating average order value (AOV) by installment count
SELECT 
	payment_installments,
	COUNT(*) AS total_transactions,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM order_payments
WHERE payment_type = 'credit_card'
GROUP BY payment_installments
ORDER BY total_transactions DESC
LIMIT 10;

-- ============================================================================
-- SECTION 4. GEOGRAPHIC DISTRIBUTION & CATEGORY PERFORMANCE (MULTI-TABLE JOINS)
-- ============================================================================

-- Top 5 Brazilian states by delivered orders volume
SELECT 
	c.customer_state,
	COUNT(o.order_id) AS total_orders
FROM orders o
JOIN customers c
	ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_orders DESC
LIMIT 5;

-- Top 10 product categories by units sold and generated revenue
SELECT 
    t.product_category_name_english AS category_name,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
JOIN product_category_name_translation t 
    ON p.product_category_name = t.product_category_name
GROUP BY t.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

-- ============================================================================
-- SECTION 5. LOGISTICS EFFICIENCY & CUSTOMER SATISFACTION (SLA & CSAT)
-- ============================================================================

-- Overall delivery delay rate (share of SLA violations)
SELECT 
	COUNT(*) AS delivered_orders,
    SUM(CASE 
    WHEN order_delivered_customer_date > order_estimated_delivery_date 
    THEN 1 ELSE 0 
    END) AS delayed_orders,
    ROUND(SUM(CASE 
    WHEN order_delivered_customer_date > order_estimated_delivery_date 
    THEN 1 ELSE 0 
    END) * 100.0 / COUNT(*), 2) AS delay_rate_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- Correlation between delivery timeliness, review scores, and 1-star ratings
SELECT 
    CASE 
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Delayed'
        ELSE 'On Time'
    END AS delivery_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    ROUND(SUM(CASE WHEN r.review_score = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct_1_star_reviews
FROM orders o
JOIN order_reviews r 
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

-- ============================================================================
-- SECTION 6. TIME-SERIES GROWTH DYNAMICS (MONTH-OVER-MONTH PERFORMANCE)
-- ============================================================================

-- Monthly order volume and revenue trend during the regular operating window (2017-01 to 2018-08)
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY order_month
ORDER BY order_month;

-- ============================================================================
-- SECTION 7. CUSTOMER SEGMENTATION (RFM ANALYSIS USING CTE)
-- ============================================================================

-- Segmentation based on Recency (inactivity period) and Monetary value (total spend)
WITH customer_rfm AS (
    SELECT 
        c.customer_unique_id,
        DATEDIFF('2018-09-01', MAX(o.order_purchase_timestamp)) AS days_since_last_order,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(oi.price), 2) AS total_spend
    FROM customers c
    JOIN orders o 
		ON c.customer_id = o.customer_id
    JOIN order_items oi 
		ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
		AND o.order_purchase_timestamp < '2018-09-01'
    GROUP BY c.customer_unique_id
)
SELECT 
    CASE 
        WHEN days_since_last_order < 180 AND total_spend >= 150 
        THEN 'Active High Value (VIP)'
        WHEN days_since_last_order < 180 AND total_spend < 150  
        THEN 'Active Regular'
        WHEN days_since_last_order >= 180 AND total_spend >= 150 
        THEN 'At Risk (High Spend, Inactive)'
        ELSE 'Lost / Churned'
    END AS rfm_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spend), 2) AS avg_spend,
    ROUND(AVG(days_since_last_order), 0) AS avg_days_inactive
FROM customer_rfm
GROUP BY rfm_segment
ORDER BY avg_spend DESC;





