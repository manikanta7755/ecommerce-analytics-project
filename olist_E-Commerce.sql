Create database olist_ecommerce
use olist_ecommerce


CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_city VARCHAR(50),
    customer_state VARCHAR(5))

CREATE TABLE orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP
)

CREATE TABLE order_items (
    order_id VARCHAR(50),
    product_id VARCHAR(50),
    price FLOAT,
    freight_value FLOAT)


CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_type VARCHAR(20),
    payment_value FLOAT
)


BULK INSERT Customers
FROM 'D:\data analyst project\customers.csv'
WITH (
    FIRSTROW = 2,              -- skip header row
    FIELDTERMINATOR = ',',     -- CSV delimiter
    ROWTERMINATOR = '\n',      -- new line
    TABLOCK
)


BULK INSERT orders
FROM 'D:\data analyst project\orders.csv'
WITH (
    FIRSTROW = 2,              -- skip header row
    FIELDTERMINATOR = ',',     -- CSV delimiter
    ROWTERMINATOR = '\n',      -- new line
    TABLOCK
)

BULK INSERT order_items
FROM 'D:\data analyst project\order_items.csv'
WITH (
    FIRSTROW = 2,              -- skip header row
    FIELDTERMINATOR = ',',     -- CSV delimiter
    ROWTERMINATOR = '\n',      -- new line
    TABLOCK
)

BULK INSERT payments
FROM 'D:\data analyst project\order_payments.csv'
WITH (
    FIRSTROW = 2,              -- skip header row
    FIELDTERMINATOR = ',',     -- CSV delimiter
    ROWTERMINATOR = '\n',      -- new line
    TABLOCK
)

select * from customers
select * from orders
select * from order_items
select * from payments


--------------- Total Revenue ------------------------------

select * from payments

SELECT ROUND(SUM(payment_value),2) AS total_revenue
FROM payments


--------------Monthly Revenue Trend ------------------------

select * from orders
select * from payments

SELECT 
    DATEname(month,o.order_purchase_timestamp) AS month,
    ROUND(SUM(p.payment_value),2) AS revenue
FROM orders o
JOIN payments p ON o.order_id = p.order_id
GROUP BY DATEname(month,o.order_purchase_timestamp)

------------  Top 10 Revenue-Generating Customers   ----------------

SELECT top 10
    o.customer_id,
    ROUND(SUM(p.payment_value),2) AS total_spent
FROM orders o
JOIN payments p ON o.order_id = p.order_id
GROUP BY o.customer_id
ORDER BY total_spent DESC


------------ Repeat vs New Customers  ------------------------

SELECT 
    CASE 
        WHEN order_count = 1 THEN 'New'
        ELSE 'Repeat'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT customer_id, COUNT(order_id) AS order_count
    FROM orders
    GROUP BY customer_id
) t
GROUP BY CASE 
        WHEN order_count = 1 THEN 'New'
        ELSE 'Repeat'
    END


--------- Top Selling Products --------------------------

SELECT top 10
    product_id,
    COUNT(*) AS total_orders
FROM order_items
GROUP BY product_id
ORDER BY total_orders DESC

---------- Average Order Value (AOV)  --------------------

SELECT 
    ROUND(SUM(payment_value) / COUNT(DISTINCT order_id),2) AS avg_order_value
FROM payments;


--------------- State-wise Revenue  ----------------------------

SELECT 
    c.customer_state,
    ROUND(SUM(p.payment_value),2) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;


