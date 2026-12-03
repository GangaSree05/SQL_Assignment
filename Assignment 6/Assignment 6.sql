-- database
create database RetailSalesDB
--using db
USE RetailSalesDB;
--creating tables
--customers table

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(150),
    phone VARCHAR(20),
    city VARCHAR(50)
);


--products table

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);

--orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

--order_items table
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);

--inserting customer values
INSERT INTO customers VALUES
(1, 'Anu', 'anu@gmail.com', '9876543210', 'Coimbatore'),
(2, 'Bala', 'bala.gmail.com', '98765-43210', 'Madurai'),
(3, 'Charu', 'charu@yahoo.com', '9123456780', 'Chennai'),
(4, 'Deepak', 'deepak@abc', '12345', 'Trichy'),
(5, 'Esha', 'esha@gmail.com', '9988776655', 'Coimbatore'),
(6, 'Farhan', 'farhan@gmail.com', '9876543211', 'Chennai'),
(7, 'Gita', 'gita@@mail.com', '98AB456789', 'Madurai');

 --inserting products value
 
INSERT INTO products VALUES
(101, 'Laptop', 'Electronics'),
(102, 'Mobile', 'Electronics'),
(103, 'Headphones', 'Accessories'),
(104, 'Chair', 'Furniture'),
(105, 'Mouse', 'Accessories');

--inserting order values

INSERT INTO orders VALUES
(1001, 1, '2026-01-05'),
(1002, 1, '2026-01-20'),
(1003, 2, '2026-02-02'),
(1004, 3, '2026-02-02'),
(1005, 3, '2026-03-15'),
(1006, 4, '2026-03-15'),
(1007, 5, '2026-03-16'),
(1008, 1, '2026-03-16'),
(1009, 1, '2026-03-17');

-- insert order_items value

INSERT INTO order_items VALUES
(1, 1001, 101, 1, 50000),
(2, 1001, 102, 1, 20000),
(3, 1002, 103, 2, 1500),
(4, 1003, 102, 1, 20000),
(5, 1004, 104, 2, 5000),
(6, 1005, 101, 1, 50000),
(7, 1006, 105, 3, 500),
(8, 1007, 103, 1, 1500),
(9, 1008, 102, 2, 20000),
(10, 1009, 101, 1, 50000);
select * from customers
select * from products;
select * from orders;
select * from order_items;

--top 5 products by revenue
SELECT TOP 5
p.product_name,
SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

--month wise sales
SELECT
MONTH(o.order_date) AS month,
SUM(oi.quantity * oi.unit_price) AS sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY MONTH(o.order_date);

--customers with more than three orders (HAVING)
SELECT
c.customer_name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 3;

--Average basket value per city
SELECT
c.city,
AVG(oi.quantity * oi.unit_price) AS average_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.city;

--Orders without payment (LEFT JOIN)
-- payment table
CREATE TABLE payments (
payment_id INT PRIMARY KEY,
order_id INT,
payment_status VARCHAR(20)
);
select * from payments

SELECT o.order_id
FROM orders o
LEFT JOIN payments p
ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;


--Customers with no orders
SELECT c.customer_name
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

--Category-wise revenue
SELECT
p.category,
SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.category;

--Day with highest sales
SELECT TOP 1
o.order_date,
SUM(oi.quantity * oi.unit_price) AS sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY sales DESC;

--string, date and mathematical functions

-- 1. UPPER():
SELECT customer_id,
UPPER(customer_name) AS customer_name
FROM customers;


-- 2. CONCAT():
SELECT CONCAT(customer_name, ' ', city) FROM customers;

-- 3. DATEDIFF(): 
SELECT DATEDIFF(DAY, order_date, GETDATE()) as date
FROM orders;


-- 4. FORMAT(): 

SELECT FORMAT(order_date, 'dd-MM-yyyy')
FROM orders;

-- 5. ROUND(): 

SELECT ROUND(AVG(unit_price), 2)
FROM order_items;

-- Use REGEXP_LIKE to find customers with invalid email or phone formats and REGEXP_REPLACE to clean them
--Find customers with invalid email
SELECT *
FROM customers
WHERE NOT 
REGEXP_LIKE(email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')

--Find customers with invalid phone
SELECT *
FROM customers
WHERE NOT REGEXP_LIKE(phone, '^[0-9]{10}$');

--Clean email using REGEXP_REPLACE
SELECT
customer_name,
REGEXP_REPLACE(email, '[^A-Za-z0-9@._-]', '') AS cleaned_email
FROM customers;

--Clean phone using REGEXP_REPLACE
SELECT
customer_name,
phone,
REGEXP_REPLACE(phone, '[^0-9]', '') AS cleaned_phone
FROM customers;

--Demonstrate NULL behaviour in COUNT(*), COUNT(column) and AVG with an example.

CREATE TABLE sales_demo (
    sale_id INT,
    amount DECIMAL(10,2)
);
select * from sales_demo
INSERT INTO sales_demo VALUES
(1, 100),
(2, 200),
(3, NULL),
(4, 300),
(5, NULL);

select * from sales_demo
SELECT
    COUNT(*) AS total_rows,
    COUNT(amount) AS non_null_values,
    AVG(amount) AS average_amount
FROM sales_demo;
