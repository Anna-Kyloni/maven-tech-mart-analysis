/*
===================================================================
MAVEN TECH MART - DATA ARCHITECTURE & REPORTING SCRIPT
Author: Portfolio Project (SQL Analytics Portfolio)
===================================================================
*/-- Step 1: Establish Environment Context
CREATE DATABASE IF NOT EXISTS maventech;
USE maventech;-- Step 2: DDL Schema Construction
CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2),
    cost DECIMAL(10,2)
);
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    join_date DATE,
    city VARCHAR(50)
);
CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME,
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE IF NOT EXISTS order_details (
    order_id INT,
    product_id INT,
    quantity INT,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
-- ================================================================
-- ANALYTICAL QUERIES (BUSINESS INTELLIGENCE LAYER)-- ================================================================-- Query 1: VIP Customer Value Tracking
SELECT 
    c.customer_id, 
    c.customer_name, 
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(od.quantity * p.price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
JOIN products p ON od.product_id = p.product_id
WHERE o.status != 'Cancelled'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;-- Query 2: Category Unit Margins & Revenue Yield
SELECT 
    p.category,
    SUM(od.quantity) AS units_sold,
    SUM(od.quantity * p.price) AS total_revenue,
    SUM(od.quantity * (p.price - p.cost)) AS total_profit
FROM order_details od
JOIN products p ON od.product_id = p.product_id
JOIN orders o ON od.order_id = o.order_id
WHERE o.status != 'Cancelled'
GROUP BY p.category
ORDER BY total_profit DESC;-- Query 3: Hourly Order Velocity (Seasonality)
SELECT 
    HOUR(order_date) AS order_hour,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY HOUR(order_date)
ORDER BY total_orders DESC;
