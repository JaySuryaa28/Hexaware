
IF DB_ID('LogisticsSet1DB') IS NULL
BEGIN
    CREATE DATABASE LogisticsSet1DB;
END;
GO

USE LogisticsSet1DB;
GO

DROP TABLE IF EXISTS delivery_events;
DROP TABLE IF EXISTS shipments;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS carriers;
DROP TABLE IF EXISTS hubs;
GO

CREATE TABLE hubs (
    hub_id INT PRIMARY KEY,
    hub_name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE carriers (
    carrier_id INT PRIMARY KEY,
    carrier_name VARCHAR(100)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    supervisor_id INT,
    hub_id INT,
    FOREIGN KEY (supervisor_id) REFERENCES employees(employee_id),
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id)
);

CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY,
    customer_id INT,
    carrier_id INT,
    origin_hub_id INT,
    destination_hub_id INT,
    ship_date DATE,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    shipping_cost DECIMAL(10,2),
    status VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (carrier_id) REFERENCES carriers(carrier_id),
    FOREIGN KEY (origin_hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (destination_hub_id) REFERENCES hubs(hub_id)
);

CREATE TABLE delivery_events (
    event_id INT PRIMARY KEY,
    shipment_id INT,
    event_date DATE,
    event_status VARCHAR(50),
    remarks VARCHAR(200),
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id)
);

INSERT INTO hubs VALUES
(1,'Chennai Hub','Chennai'),
(2,'Coimbatore Hub','Coimbatore'),
(3,'Madurai Hub','Madurai'),
(4,'Trichy Hub','Trichy');

INSERT INTO carriers VALUES
(1,'FastTrack Logistics'),
(2,'SafeShip Express'),
(3,'QuickMove Couriers');

INSERT INTO customers VALUES
(1,'Arun Kumar','Chennai'),
(2,'Priya Sharma','Coimbatore'),
(3,'Rahul Raj','Madurai'),
(4,'Divya Sri','Salem');

INSERT INTO employees VALUES
(101,'Ramesh',NULL,1);

INSERT INTO employees VALUES
(102,'Suresh',101,2),
(103,'Karthik',101,3),
(104,'Vijay',102,1),
(105,'Nithya',102,2);

INSERT INTO shipments VALUES
(1001,1,1,1,2,'2026-01-01','2026-01-03','2026-01-07',500,'Delivered'),
(1002,2,2,2,3,'2026-01-05','2026-01-08','2026-01-09',700,'Delivered'),
(1003,3,1,1,3,'2026-01-10','2026-01-12','2026-01-12',450,'Delivered'),
(1004,1,3,3,1,'2026-01-11','2026-01-13','2026-01-18',900,'Delivered'),
(1005,4,2,2,1,'2026-01-15','2026-01-18',NULL,650,'In Transit'),
(1006,2,3,1,4,'2026-01-20','2026-01-22','2026-01-25',800,'Delivered'),
(1007,3,1,3,2,'2026-01-21','2026-01-24','2026-01-24',550,'Delivered'),
(1008,4,2,2,3,'2026-01-25','2026-01-27','2026-01-31',750,'Delivered'),
(1009,1,1,1,4,'2026-01-26','2026-01-28','2026-01-28',600,'Delivered'),
(1010,1,2,1,3,'2026-01-27','2026-01-29','2026-01-29',400,'Delivered');

INSERT INTO delivery_events VALUES
(1,1001,'2026-01-01','Picked Up','Shipment collected'),
(2,1001,'2026-01-07','Delivered','Delivered late'),
(3,1002,'2026-01-05','Picked Up','Shipment collected'),
(4,1002,'2026-01-09','Delivered','Delivered'),
(5,1003,'2026-01-10','Picked Up','Shipment collected'),
(6,1003,'2026-01-12','Delivered','Delivered on time'),
(7,1004,'2026-01-11','Picked Up','Shipment collected'),
(8,1004,'2026-01-18','Delivered','Delivery delayed'),
(9,1005,'2026-01-15','Picked Up','Shipment collected'),
(10,1006,'2026-01-20','Picked Up','Shipment collected'),
(11,1006,'2026-01-25','Delivered','Delivered late'),
(12,1007,'2026-01-21','Delivered','Delivered on time'),
(13,1008,'2026-01-25','Delivered','Delivered late'),
(14,1009,'2026-01-26','Delivered','Delivered on time'),
(15,1010,'2026-01-27','Delivered','Delivered on time');
GO

-- 1. Shipments delayed by more than 2 days

SELECT
    sh.shipment_id,
    c.carrier_name,
    DATEDIFF(DAY, sh.expected_delivery_date, sh.actual_delivery_date) AS delay_days
FROM shipments sh
INNER JOIN carriers c
    ON sh.carrier_id = c.carrier_id
WHERE sh.actual_delivery_date IS NOT NULL
AND DATEDIFF(DAY, sh.expected_delivery_date, sh.actual_delivery_date) > 2;


-- 2. Hubs with no outgoing shipments

SELECT
    h.hub_id,
    h.hub_name
FROM hubs h
LEFT JOIN shipments sh
    ON h.hub_id = sh.origin_hub_id
WHERE sh.shipment_id IS NULL;


-- 3. Employees and their supervisors

SELECT
    e.employee_name AS employee,
    s.employee_name AS supervisor
FROM employees e
LEFT JOIN employees s
    ON e.supervisor_id = s.employee_id;


-- 4. Complete shipment details

SELECT
    sh.shipment_id,
    cu.customer_name,
    ca.carrier_name,
    h1.hub_name AS origin_hub,
    h2.hub_name AS destination_hub,
    sh.shipping_cost,
    sh.status
FROM shipments sh
INNER JOIN customers cu
    ON sh.customer_id = cu.customer_id
INNER JOIN carriers ca
    ON sh.carrier_id = ca.carrier_id
INNER JOIN hubs h1
    ON sh.origin_hub_id = h1.hub_id
INNER JOIN hubs h2
    ON sh.destination_hub_id = h2.hub_id;


-- 5. All customers and their shipments

SELECT
    cu.customer_id,
    cu.customer_name,
    sh.shipment_id
FROM customers cu
LEFT JOIN shipments sh
    ON cu.customer_id = sh.customer_id;


-- 6. Full outer join using LEFT JOIN, RIGHT JOIN and UNION

SELECT
    h.hub_id,
    h.hub_name,
    sh.shipment_id
FROM hubs h
LEFT JOIN shipments sh
    ON h.hub_id = sh.origin_hub_id

UNION

SELECT
    h.hub_id,
    h.hub_name,
    sh.shipment_id
FROM hubs h
RIGHT JOIN shipments sh
    ON h.hub_id = sh.origin_hub_id;


-- 7. Shipment count and average delay per carrier

SELECT
    ca.carrier_name,
    COUNT(sh.shipment_id) AS total_shipments,
    ROUND(
        AVG(CAST(DATEDIFF(DAY, sh.expected_delivery_date, sh.actual_delivery_date) AS DECIMAL(10,2))),
        2
    ) AS average_delay
FROM carriers ca
LEFT JOIN shipments sh
    ON ca.carrier_id = sh.carrier_id
    AND sh.actual_delivery_date IS NOT NULL
GROUP BY ca.carrier_id, ca.carrier_name;


-- 8. Shipments with shipping cost above the overall average

SELECT
    shipment_id,
    shipping_cost
FROM shipments
WHERE shipping_cost > (
    SELECT AVG(shipping_cost)
    FROM shipments
);


-- 9. Customers who have shipped to every hub

SELECT
    cu.customer_id,
    cu.customer_name
FROM customers cu
WHERE NOT EXISTS (
    SELECT 1
    FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM shipments sh
        WHERE sh.customer_id = cu.customer_id
        AND sh.destination_hub_id = h.hub_id
    )
);


-- 10. Customers who have shipments delivered to Madurai Hub

SELECT
    customer_id,
    customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
    WHERE destination_hub_id = 3
);


-- 11. Carriers whose average delay is above the overall average delay

SELECT
    ca.carrier_id,
    ca.carrier_name
FROM carriers ca
WHERE (
    SELECT AVG(CAST(DATEDIFF(DAY, sh.expected_delivery_date, sh.actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments sh
    WHERE sh.carrier_id = ca.carrier_id
    AND sh.actual_delivery_date IS NOT NULL
) > (
    SELECT AVG(CAST(DATEDIFF(DAY, expected_delivery_date, actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments
    WHERE actual_delivery_date IS NOT NULL
);


-- 12. Carriers whose average delay is greater than ANY carrier average delay

SELECT
    ca.carrier_name
FROM carriers ca
WHERE (
    SELECT AVG(CAST(DATEDIFF(DAY, sh.expected_delivery_date, sh.actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments sh
    WHERE sh.carrier_id = ca.carrier_id
    AND sh.actual_delivery_date IS NOT NULL
) > ANY (
    SELECT AVG(CAST(DATEDIFF(DAY, sh2.expected_delivery_date, sh2.actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments sh2
    WHERE sh2.actual_delivery_date IS NOT NULL
    GROUP BY sh2.carrier_id
);


-- 13. Carriers whose average delay is greater than ALL other carrier average delays

SELECT
    ca.carrier_name
FROM carriers ca
WHERE (
    SELECT AVG(CAST(DATEDIFF(DAY, sh.expected_delivery_date, sh.actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments sh
    WHERE sh.carrier_id = ca.carrier_id
    AND sh.actual_delivery_date IS NOT NULL
) > ALL (
    SELECT AVG(CAST(DATEDIFF(DAY, sh2.expected_delivery_date, sh2.actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments sh2
    WHERE sh2.actual_delivery_date IS NOT NULL
    AND sh2.carrier_id <> ca.carrier_id
    GROUP BY sh2.carrier_id
);


-- 14. Customers who have at least one shipment using IN

SELECT
    customer_id,
    customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
);


-- 15. Customers who have at least one shipment using INNER JOIN

SELECT DISTINCT
    cu.customer_id,
    cu.customer_name
FROM customers cu
INNER JOIN shipments sh
    ON cu.customer_id = sh.customer_id;


-- 16. Shipments with cost above average using a subquery

SELECT
    shipment_id,
    shipping_cost
FROM shipments
WHERE shipping_cost > (
    SELECT AVG(shipping_cost)
    FROM shipments
);


-- 17. Shipments with cost above average using a derived table

SELECT
    sh.shipment_id,
    sh.shipping_cost
FROM shipments sh
INNER JOIN (
    SELECT AVG(shipping_cost) AS average_cost
    FROM shipments
) avg_cost
    ON sh.shipping_cost > avg_cost.average_cost;


-- 18. Second-highest shipping cost for each hub

SELECT
    h.hub_name,
    (
        SELECT MAX(sh.shipping_cost)
        FROM shipments sh
        WHERE sh.origin_hub_id = h.hub_id
        AND sh.shipping_cost < (
            SELECT MAX(sh2.shipping_cost)
            FROM shipments sh2
            WHERE sh2.origin_hub_id = h.hub_id
        )
    ) AS second_highest_shipping_cost
FROM hubs h;
