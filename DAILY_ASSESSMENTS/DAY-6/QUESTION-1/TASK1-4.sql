CREATE DATABASE IF NOT EXISTS RetailSalesSet1DB;
USE RetailSalesSet1DB;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    city VARCHAR(50),
    email VARCHAR(100),
    registration_date DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT UNIQUE,
    payment_date DATE,
    amount DECIMAL(10,2),
    payment_method VARCHAR(30),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO customers VALUES
(1,'Arun','Kumar','Chennai','arun@gmail.com','2025-01-10'),
(2,'Priya','Sharma','Coimbatore','priya@gmail.com','2025-02-15'),
(3,'Rahul','Raj','Chennai','rahul@gmail.com','2025-03-20'),
(4,'Divya','Sri','Madurai','divya@gmail.com','2025-04-12'),
(5,'Karthik','Raja','Coimbatore','karthik@gmail.com','2025-05-18'),
(6,'Meena','Devi','Salem','meena@gmail.com','2025-06-25');

INSERT INTO products VALUES
(101,'Laptop','Electronics',50000),
(102,'Mouse','Accessories',500),
(103,'Chair','Furniture',5000),
(104,'Desk','Furniture',8000),
(105,'Mobile Phone','Electronics',30000),
(106,'Notebook','Stationery',100),
(107,'Pen','Stationery',20);

INSERT INTO orders VALUES
(1001,1,'2026-01-05'),
(1002,1,'2026-01-10'),
(1003,1,'2026-02-02'),
(1004,1,'2026-02-15'),
(1005,2,'2026-01-07'),
(1006,2,'2026-02-20'),
(1007,3,'2026-03-03'),
(1008,4,'2026-03-05'),
(1009,4,'2026-03-10'),
(1010,5,'2026-03-15');

INSERT INTO order_items VALUES
(1,1001,101,1,50000),
(2,1001,102,2,500),
(3,1002,105,1,30000),
(4,1002,102,1,500),
(5,1003,101,1,50000),
(6,1003,103,1,5000),
(7,1004,104,1,8000),
(8,1005,105,1,30000),
(9,1005,106,5,100),
(10,1006,103,2,5000),
(11,1007,101,1,50000),
(12,1007,107,10,20),
(13,1008,104,1,8000),
(14,1008,103,1,5000),
(15,1009,105,1,30000),
(16,1010,106,10,100);

INSERT INTO payments VALUES
(501,1001,'2026-01-05',51000,'UPI'),
(502,1002,'2026-01-10',30500,'Card'),
(503,1003,'2026-02-02',55000,'UPI'),
(504,1005,'2026-01-07',30500,'Cash'),
(505,1006,'2026-02-20',10000,'Card'),
(506,1007,'2026-03-03',50200,'UPI'),
(507,1009,'2026-03-10',30000,'Cash');

SELECT p.product_id,p.product_name,p.category,
SUM(oi.quantity*oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi ON p.product_id=oi.product_id
GROUP BY p.product_id,p.product_name,p.category
ORDER BY total_revenue DESC
LIMIT 5;

SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
ROUND(SUM(oi.quantity*oi.unit_price),2) AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY DATE_FORMAT(o.order_date,'%Y-%m')
ORDER BY sales_month;

SELECT c.customer_id,
CONCAT(c.first_name,' ',c.last_name) AS customer_name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
GROUP BY c.customer_id,c.first_name,c.last_name
HAVING COUNT(o.order_id)>3;

SELECT c.city,
ROUND(AVG(ot.basket_value),2) AS average_basket_value
FROM customers c
JOIN (
    SELECT o.order_id,o.customer_id,
    SUM(oi.quantity*oi.unit_price) AS basket_value
    FROM orders o
    JOIN order_items oi ON o.order_id=oi.order_id
    GROUP BY o.order_id,o.customer_id
) ot ON c.customer_id=ot.customer_id
GROUP BY c.city
ORDER BY average_basket_value DESC;

SELECT o.order_id,o.customer_id,o.order_date,
p.payment_id,p.amount
FROM orders o
LEFT JOIN payments p ON o.order_id=p.order_id
WHERE p.payment_id IS NULL;

SELECT c.customer_id,
CONCAT(c.first_name,' ',c.last_name) AS customer_name,
c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id=o.customer_id
WHERE o.order_id IS NULL;

WITH category_revenue AS (
    SELECT p.category,
    SUM(oi.quantity*oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id=oi.product_id
    GROUP BY p.category
)
SELECT category,revenue AS category_revenue,
ROUND(revenue*100.0/SUM(revenue) OVER(),2) AS revenue_percentage
FROM category_revenue
ORDER BY revenue DESC;

SELECT o.order_date,
SUM(oi.quantity*oi.unit_price) AS daily_sales
FROM orders o
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;

SELECT o.order_id,
UPPER(c.first_name) AS customer_first_name,
CONCAT('Dear ',c.first_name,' ',c.last_name) AS customer_greeting,
o.order_date,
DATEDIFF(CURDATE(),o.order_date) AS days_since_order,
FORMAT(SUM(oi.quantity*oi.unit_price),2) AS formatted_order_value,
ROUND(SUM(oi.quantity*oi.unit_price),2) AS rounded_order_value
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY o.order_id,c.first_name,c.last_name,o.order_date
ORDER BY o.order_id;

SELECT
COUNT(*) AS total_order_records,
COUNT(p.payment_id) AS orders_with_payment,
AVG(p.amount) AS average_payment_amount
FROM orders o
LEFT JOIN payments p ON o.order_id=p.order_id;

SELECT
COUNT(*) AS total_rows,
COUNT(amount) AS non_null_amounts,
AVG(amount) AS average_amount
FROM payments;
