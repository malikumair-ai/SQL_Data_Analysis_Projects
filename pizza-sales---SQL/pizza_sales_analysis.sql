-- =====================================================================
-- PIZZA SALES ANALYSIS  |  PostgreSQL
-- Is ek file me: 1) Tables  2) Data import  3) Questions ki queries
--
-- Run (project root folder se):
--   psql -U postgres -d pizza_sales -f pizza_sales_analysis.sql
--
-- Pehle database bana lo:  CREATE DATABASE pizza_sales;
-- Note: \copy psql ka command hai. pgAdmin/DBeaver me use karna ho to
--       STEP 2 ke bajaye tables par right-click > Import/Export Data use karo.
-- =====================================================================


-- =====================================================================
-- STEP 1: CREATE TABLES
-- =====================================================================
DROP TABLE IF EXISTS order_details CASCADE;
DROP TABLE IF EXISTS orders        CASCADE;
DROP TABLE IF EXISTS pizzas        CASCADE;
DROP TABLE IF EXISTS pizza_types   CASCADE;

CREATE TABLE pizza_types (
    pizza_type_id VARCHAR(50)  PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    category      VARCHAR(50)  NOT NULL,
    ingredients   TEXT
);

CREATE TABLE pizzas (
    pizza_id      VARCHAR(50)   PRIMARY KEY,
    pizza_type_id VARCHAR(50)   NOT NULL REFERENCES pizza_types (pizza_type_id),
    size          VARCHAR(5)    NOT NULL,
    price         NUMERIC(6, 2) NOT NULL
);

CREATE TABLE orders (
    order_id INT  PRIMARY KEY,
    date     DATE NOT NULL,
    time     TIME NOT NULL
);

CREATE TABLE order_details (
    order_details_id INT         PRIMARY KEY,
    order_id         INT         NOT NULL REFERENCES orders (order_id),
    pizza_id         VARCHAR(50) NOT NULL REFERENCES pizzas (pizza_id),
    quantity         INT         NOT NULL
);


-- =====================================================================
-- STEP 2: IMPORT DATA  (CSV files "data" folder me hain)
-- pizza_types.csv Windows-1252 encoding me hai, isliye ENCODING 'WIN1252'
-- =====================================================================
\copy pizza_types   FROM 'data/pizza_types.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'WIN1252')
\copy pizzas        FROM 'data/pizzas.csv'        WITH (FORMAT csv, HEADER true)
\copy orders        FROM 'data/orders.csv'        WITH (FORMAT csv, HEADER true)
\copy order_details FROM 'data/order_details.csv' WITH (FORMAT csv, HEADER true)

-- Import check (rows: 32, 96, 21350, 48620)
SELECT 'pizza_types' AS table_name, COUNT(*) AS total_rows FROM pizza_types
UNION ALL SELECT 'pizzas',        COUNT(*) FROM pizzas
UNION ALL SELECT 'orders',        COUNT(*) FROM orders
UNION ALL SELECT 'order_details', COUNT(*) FROM order_details;


-- =====================================================================
-- STEP 3: QUESTIONS
-- =====================================================================

-- ############################  BASIC  ################################

-- Q1. Retrieve the total number of orders placed.
SELECT COUNT(order_id) AS total_orders
FROM orders;


-- Q2. Calculate the total revenue generated from pizza sales.
SELECT ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p ON p.pizza_id = od.pizza_id;


-- Q3. Identify the highest-priced pizza.
SELECT pt.name, p.size, p.price
FROM pizzas p
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;


-- Q4. Identify the most common pizza size ordered.
--     (top row = most common size, quantity ke hisab se)
SELECT p.size,
       COUNT(od.order_details_id) AS order_lines,
       SUM(od.quantity)           AS total_quantity
FROM order_details od
JOIN pizzas p ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY total_quantity DESC;


-- Q5. List the top 5 most ordered pizza types along with their quantities.
SELECT pt.name, SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p       ON p.pizza_id = od.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;


-- ##########################  INTERMEDIATE  ###########################

-- Q6. Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT pt.category, SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p       ON p.pizza_id = od.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.category
ORDER BY total_quantity DESC;


-- Q7. Determine the distribution of orders by hour of the day.
SELECT EXTRACT(HOUR FROM time)::INT AS order_hour,
       COUNT(order_id)              AS order_count
FROM orders
GROUP BY order_hour
ORDER BY order_hour;


-- Q8. Join relevant tables to find the category-wise distribution of pizzas.
--     (menu me har category ki kitni pizza types hain)
SELECT category, COUNT(pizza_type_id) AS pizza_types_count
FROM pizza_types
GROUP BY category
ORDER BY pizza_types_count DESC;


-- Q9. Group the orders by date and calculate the average number of pizzas ordered per day.
WITH daily AS (
    SELECT o.date, SUM(od.quantity) AS pizzas_per_day
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY o.date
)
SELECT ROUND(AVG(pizzas_per_day), 0) AS avg_pizzas_per_day
FROM daily;


-- Q10. Determine the top 3 most ordered pizza types based on revenue.
SELECT pt.name,
       ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM order_details od
JOIN pizzas p       ON p.pizza_id = od.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;


-- ############################  ADVANCED  #############################

-- Q11. Calculate the percentage contribution of each pizza type to total revenue.
SELECT pt.name,
       ROUND(SUM(od.quantity * p.price), 2) AS revenue,
       ROUND(100 * SUM(od.quantity * p.price)
             / SUM(SUM(od.quantity * p.price)) OVER (), 2) AS revenue_pct
FROM order_details od
JOIN pizzas p       ON p.pizza_id = od.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.name
ORDER BY revenue DESC;


-- Q12. Analyze the cumulative revenue generated over time.
WITH daily_revenue AS (
    SELECT o.date, SUM(od.quantity * p.price) AS revenue
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    JOIN pizzas p         ON p.pizza_id = od.pizza_id
    GROUP BY o.date
)
SELECT date,
       ROUND(revenue, 2) AS daily_revenue,
       ROUND(SUM(revenue) OVER (ORDER BY date), 2) AS cumulative_revenue
FROM daily_revenue
ORDER BY date;


-- Q13. Determine the top 3 most ordered pizza types based on revenue for each pizza category.
WITH type_revenue AS (
    SELECT pt.category,
           pt.name,
           SUM(od.quantity * p.price) AS revenue
    FROM order_details od
    JOIN pizzas p       ON p.pizza_id = od.pizza_id
    JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
    GROUP BY pt.category, pt.name
),
ranked AS (
    SELECT category, name, revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM type_revenue
)
SELECT category, name, ROUND(revenue, 2) AS revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY category, rnk;
