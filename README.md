# Maven Tech Mart - E-Commerce Sales & Profitability SQL Analysis

Developed By : Kyloni Anna - Sofia


## Project Overview
This project focuses on executing exploratory data analysis (EDA) and extracting Business Intelligence (BI) from an e-commerce platform schema (`maventech`). The analysis deep-dives into customer purchasing power, inventory item profitability margins, and temporal transaction patterns to deliver actionable, data-driven strategy recommendations to senior stakeholder management.

## Key Insights & Executive Decisions

### 1. Customer Concentration (VIP Target Segments)
The transactional audit isolated key high-value accounts driving top-line revenue metrics:
* **John Doe:** $2,750.00 total spent across 2 orders.
* **Maria Penta:** $1,650.00 total spent across 2 orders.
* **Eleni K.:** $1,350.00 total spent across 1 order.

**Business Strategy:** John Doe alone represents nearly **48% of successful platform revenue**. This extreme concentration means customer retention policies and premium loyalty workflows must be established immediately to minimize high-value churn risks.

### 2. Product Profit Margin Analysis
While raw sales volumes are historically driven by high-ticket electronics, tracking the actual profit-to-cost difference presents a clearer view of financial velocity:
* **Phones:** Generated the highest total revenue ($3,400.00) and net profit ($1,400.00), operating at a **41.1% margin**.
* **Accessories:** Generated $950.00 in revenue but captured **$590.00 in pure profit**, driving an outstanding **62.1% profit margin**.
* **Laptops:** Operated at the lowest structural profit margin (**35.7%**).

**Business Strategy:** Management should optimize the store UI layout to push accessory bundle attachments during the phone and laptop checkout checkout flows, capitalizing on the high-margin nature of accessories.

---

## Technical Architecture & Production Code Base
Save the script below as `maven_tech_analytics.sql` to execute the full processing pipeline.

```sql
/*
===================================================================
MAVEN TECH MART - REVENUE & CUSTOMER INTELLIGENCE PIPELINE
===================================================================
*/

CREATE DATABASE IF NOT EXISTS maventech;
USE maventech;

-- Query 1: High-Net-Worth Customer Isolation (VIP Segment)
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
ORDER BY total_spent DESC;

-- Query 2: Category Profit Margin Performance Matrix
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
ORDER BY total_profit DESC;

-- Query 3: Hourly Transaction Volume Trends
SELECT 
    HOUR(order_date) AS order_hour,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY HOUR(order_date)
ORDER BY total_orders DESC;