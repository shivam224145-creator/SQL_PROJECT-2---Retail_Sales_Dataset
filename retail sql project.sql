-- CREATE TABLE customers (
--     customer_id INT PRIMARY KEY,
--     customer_name VARCHAR(100),
-- 	gender varchar(50),
-- 	age int,
--     city VARCHAR(100),
--     join_date DATE,
-- 	region VARCHAR(50)
-- );
-- select *from customers;


-- CREATE TABLE orders (
--     order_id INT PRIMARY KEY,
--     customer_id INT REFERENCES customers(customer_id),
--     order_date DATE,
-- 	total_amount DECIMAL(10,2),
--     payment_mode VARCHAR(50),
--     order_status VARCHAR(50),
--     delivery_date date
-- );
-- select *from orders;


-- CREATE TABLE order_items (
--     product_id SERIAL PRIMARY KEY,
--     order_id INT REFERENCES orders(order_id),
--     product_name VARCHAR(100),
--     category VARCHAR(50),
--     quantity INT,
--     price DECIMAL(10,2),
--     discount DECIMAL(10,2)
-- );
-- select *from order_items;

-- Display the list of all customers names and their cities.
select customer_name, city
from customers;

-- Retrieve the details of customers who are from Delhi or Mumbai.
select customer_name, city
from customers
WHERE city IN ('Delhi', 'Mumbai');

-- Show only the orders that have status = 'Delivered'.
SELECT order_id, order_status
FROM orders
WHERE order_status = 'Delivered';

-- Retrieve all unique payment modes from the orders table.
SELECT DISTINCT payment_mode FROM orders;

-- List all orders where the total_amount is greater than ₹10,000.
select order_id, total_amount 
from orders
where total_amount > 10000;

-- Display a distinct list of all product names and their categories.
SELECT DISTINCT product_name 
FROM order_items;

-- Count the number of customers in each city (GROUP BY city).
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city;

-- Count the number of orders for each order_status.
SELECT order_status, COUNT(*) AS total_orders
FROM orders 
GROUP BY order_status;

-- Calculate the average age of all customers.
SELECT AVG(age) AS avg_age 
FROM customers;

-- Find the customer with the oldest join_date.
SELECT customer_name, age, join_date
FROM customers 
ORDER BY join_date ASC 
LIMIT 10;

-- Perform a JOIN between customers and orders tables and display:

-- Customer name

-- Order ID

-- Order amount

-- City
SELECT c.customer_name, o.order_id, o.total_amount, c.city 
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id;

-- Calculate the total revenue per region.
SELECT c.region, SUM(o.total_amount) AS total_revenue 
FROM orders o JOIN customers c 
ON o.customer_id = c.customer_id 
GROUP BY c.region;

-- Identify the city with the highest number of orders.
SELECT c.city, COUNT(o.order_id) AS total_orders 
FROM orders o JOIN customers c 
ON o.customer_id = c.customer_id 
GROUP BY c.city ORDER BY total_orders DESC 
LIMIT 5;

-- Find which payment_mode has the highest average order amount.
SELECT payment_mode, ROUND(AVG(total_amount),2) AS avg_value 
FROM orders GROUP BY payment_mode 
ORDER BY avg_value DESC;

-- Using a join, find how many orders each customer has placed.
SELECT c.customer_name, COUNT(o.order_id) AS total_orders 
FROM customers c JOIN orders o 
ON c.customer_id = o.customer_id 
GROUP BY c.customer_name
ORDER BY total_orders DESC;

-- Calculate the total quantity sold for each product category.
SELECT category, SUM(quantity) AS total_qty 
FROM order_items GROUP BY category 
ORDER BY total_qty DESC;

-- Calculate the average discount per product category.
SELECT category, AVG(discount) AS avg_discount
FROM order_items GROUP BY category
ORDER BY avg_discount DESC;

-- List all customers who have placed at least 3 orders with customer name.
SELECT c.customer_id,c.customer_name, COUNT(o.order_id) AS total_orders
FROM customers c JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) >= 3
ORDER BY total_orders DESC;

-- Find how many orders were placed in the year 2024.
SELECT COUNT(*) AS orders_2024 FROM orders 
WHERE EXTRACT(YEAR FROM order_date) = 2024;

-- Join tables to find how many total products were included in each order (SUM(quantity)).
SELECT o.order_id, c.customer_id, c.customer_name, SUM(oi.quantity) AS total_products
FROM orders o JOIN customers c 
ON o.customer_id = c.customer_id
JOIN order_items oi 
ON o.order_id = oi.order_id
GROUP BY o.order_id, c.customer_id, c.customer_name
ORDER BY total_products DESC;

-- Identify customers whose total spending exceeds ₹50,000.
-- (Hint: Join customers and orders, group by customer_id, sum(total_amount))
select c.customer_id, c.customer_name, sum(o.total_amount) as total_spent
from orders o join customers c
on o.customer_id = c.customer_id
group by c.customer_id, c.customer_name
 sum(o.total_amount) > 50000
order by total_spent DESC;


-- Retrieve the order count and total revenue from the last 18 months.
SELECT DATE_TRUNC('month', order_date) AS month,
COUNT(order_id) AS total_orders,
SUM(total_amount) AS total_revenue 
FROM orders
WHERE order_date >= CURRENT_DATE - INTERVAL '18 months'
GROUP BY DATE_TRUNC('month', order_date) 
ORDER BY total_revenue DESC;

-- Calculate the average delivery time per city (DATEDIFF(delivery_date, order_date)).
SELECT c.city, ROUND(AVG(delivery_date - order_date),2) AS avg_delivery_days
FROM orders o JOIN customers c 
ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.city;

-- Using a Window Function, find the top 3 customers by total_amount in each region.
SELECT region, customer_name, total_spent
FROM ( 
		SELECT c.region, c.customer_name, SUM(o.total_amount) AS total_spent,
		RANK()
		OVER (PARTITION BY c.region ORDER BY SUM(o.total_amount) DESC) AS rnk
		FROM customers c JOIN orders o
		ON c.customer_id = o.customer_id
    	GROUP BY c.region, c.customer_name 
		) ranked 
WHERE rnk <= 3;

-- Find products with an average discount greater than 10%.
SELECT product_name, ROUND(AVG(discount),2) AS avg_discount FROM order_items
GROUP BY product_name
HAVING AVG(discount) > 10;

-- List the top 10 most frequently sold products.
SELECT product_name, SUM(quantity) AS total_sold FROM order_items
GROUP BY product_name
ORDER BY total_sold DESC 
LIMIT 10;

-- Find the region and city generating the highest total revenue.
SELECT c.region, c.city, SUM(o.total_amount) AS total_revenue
FROM orders o JOIN customers c 
ON o.customer_id = c.customer_id
GROUP BY c.region, c.city
ORDER BY total_revenue
DESC LIMIT 2;

-- Identify customers who have never placed a “Returned” order.
SELECT DISTINCT c.customer_id, c.customer_name, o.order_status
FROM customers c JOIN orders o 
ON c.customer_id = o.customer_id
WHERE c.customer_id NOT IN (
        SELECT customer_id FROM orders 
        WHERE order_status = 'Returned');

-- Using a CTE or Subquery, find the average order value per order_status.
SELECT order_status, ROUND(AVG(total_amount),2) AS avg_value FROM orders
GROUP BY order_status;

-- Use Date Functions to display month-wise revenue trend (for dashboard insights).
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month, SUM(total_amount) AS revenue FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;

-- Which region and product category are the top performers?
SELECT c.region, oi.category, SUM(oi.quantity * oi.price) AS total_sales 
FROM customers c JOIN orders o 
ON c.customer_id = o.customer_id 
JOIN order_items oi
ON o.order_id = oi.order_id 
GROUP BY c.region, oi.category 
ORDER BY total_sales
DESC LIMIT 2;

-- Which payment method contributes the highest revenue?
SELECT payment_mode, SUM(total_amount) AS total_revenue FROM orders
GROUP BY payment_mode 
ORDER BY total_revenue DESC 
LIMIT 2;

-- What does the customer retention pattern look like (old vs new customers)?
SELECT CASE 
			WHEN join_date < '2022-01-01' THEN 'Old Customers'
											ELSE 'New Customers' 
												END AS customer_type, 
COUNT(DISTINCT o.order_id) AS total_orders,
SUM(o.total_amount) AS total_spent
FROM customers c JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY customer_type;

-- What is the relationship between discounts and revenue?
SELECT category, ROUND(AVG(discount),2) AS avg_discount,
					ROUND(SUM(quantity * price),2) AS total_sales
FROM order_items 
GROUP BY category 
ORDER BY avg_discount DESC;

-- Based on monthly sales trends, which season performs the best?
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month, 
					SUM(total_amount) AS monthly_revenue FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY monthly_revenue DESC;

