
IF DB_ID('TelecomSet3DB') IS NULL
    CREATE DATABASE TelecomSet3DB;
GO

USE TelecomSet3DB;
GO

DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS usage_records;
DROP TABLE IF EXISTS call_records;
DROP TABLE IF EXISTS subscribers;
DROP TABLE IF EXISTS plans;
GO

CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(50),
    monthly_fee DECIMAL(10,2),
    data_limit_gb DECIMAL(10,2)
);

CREATE TABLE subscribers (
    subscriber_id INT PRIMARY KEY,
    subscriber_name VARCHAR(100),
    city VARCHAR(50),
    circle VARCHAR(50),
    plan_id INT,
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE call_records (
    call_id INT PRIMARY KEY,
    subscriber_id INT,
    call_date DATE,
    duration_minutes DECIMAL(8,2),
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

CREATE TABLE usage_records (
    usage_id INT PRIMARY KEY,
    subscriber_id INT,
    usage_date DATETIME,
    data_used_gb DECIMAL(8,2),
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY,
    subscriber_id INT,
    invoice_date DATE,
    due_date DATE,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);
GO

INSERT INTO plans VALUES
(1,'Basic',399,2),
(2,'Standard',599,5),
(3,'Premium',899,10),
(4,'Unlimited',1199,20);

INSERT INTO subscribers VALUES
(101,'Arun Kumar','Chennai','Tamil Nadu',1),
(102,'Priya Sharma','Coimbatore','Tamil Nadu',2),
(103,'Rahul Raj','Madurai','Tamil Nadu',3),
(104,'Divya Sri','Salem','Tamil Nadu',1),
(105,'Karthik Raja','Chennai','Tamil Nadu',4),
(106,'Meena Devi','Coimbatore','Tamil Nadu',2),
(107,'Vijay Kumar','Trichy','Tamil Nadu',3),
(108,'Nithya Sri','Madurai','Tamil Nadu',4),
(109,'Sanjay Raj','Erode','Tamil Nadu',1),
(110,'Kavya Devi','Chennai','Tamil Nadu',2);

INSERT INTO call_records VALUES
(1,101,'2026-10-05',45),
(2,101,'2026-11-05',35),
(3,102,'2026-10-10',60),
(4,102,'2026-11-10',40),
(5,103,'2026-10-15',120),
(6,104,'2026-11-12',30),
(7,105,'2026-11-15',150),
(8,106,'2026-11-18',55),
(9,107,'2026-12-01',90),
(10,108,'2026-12-03',110),
(11,109,'2026-12-05',25),
(12,110,'2026-12-07',70);

INSERT INTO usage_records VALUES
(1,101,'2026-12-01 08:00:00',1.20),
(2,101,'2026-12-01 09:00:00',0.80),
(3,101,'2026-12-02 10:00:00',1.50),
(4,102,'2026-12-01 08:15:00',2.00),
(5,102,'2026-12-01 09:30:00',1.50),
(6,102,'2026-12-02 11:00:00',2.20),
(7,103,'2026-12-01 10:00:00',4.00),
(8,103,'2026-12-02 12:00:00',3.50),
(9,103,'2026-12-03 14:00:00',4.00),
(10,104,'2026-12-01 13:00:00',0.50),
(11,105,'2026-12-01 14:00:00',8.00),
(12,105,'2026-12-02 15:00:00',7.50),
(13,105,'2026-12-03 16:00:00',6.00),
(14,106,'2026-12-01 17:00:00',2.50),
(15,106,'2026-12-02 18:00:00',2.00),
(16,107,'2026-12-01 19:00:00',5.00),
(17,107,'2026-12-02 20:00:00',4.50),
(18,108,'2026-12-01 21:00:00',10.00),
(19,108,'2026-12-02 22:00:00',9.00);

INSERT INTO invoices VALUES
(1001,101,'2026-10-01','2026-10-15',399,'2026-10-10'),
(1002,102,'2026-10-01','2026-10-15',599,'2026-10-12'),
(1003,103,'2026-10-01','2026-10-15',899,'2026-10-14'),
(1004,104,'2026-11-01','2026-11-15',399,'2026-11-10'),
(1005,105,'2026-11-01','2026-11-15',1199,'2026-11-12'),
(1006,106,'2026-11-01','2026-11-15',599,NULL),
(1007,107,'2026-12-01','2026-12-05',899,NULL),
(1008,108,'2026-12-01','2026-12-05',1199,'2026-12-04'),
(1009,109,'2026-12-01','2026-12-05',399,NULL),
(1010,110,'2026-12-01','2026-12-05',599,'2026-12-06'),
(1011,101,'2026-12-01','2026-12-15',399,NULL),
(1012,102,'2026-12-01','2026-12-15',599,'2026-12-14');
GO

DECLARE @Today DATE = CAST(GETDATE() AS DATE);

SELECT
    p.plan_name,
    SUM(c.duration_minutes) AS total_call_minutes
FROM plans p
JOIN subscribers s ON p.plan_id = s.plan_id
JOIN call_records c ON s.subscriber_id = c.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_call_minutes DESC;

SELECT
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb,
    SUM(u.data_used_gb) AS total_data_used_gb
FROM subscribers s
JOIN plans p ON s.plan_id = p.plan_id
JOIN usage_records u ON s.subscriber_id = u.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb
HAVING SUM(u.data_used_gb) > p.data_limit_gb
ORDER BY total_data_used_gb DESC;

SELECT
    FORMAT(invoice_date, 'yyyy-MM') AS billing_month,
    SUM(amount) AS monthly_revenue
FROM invoices
GROUP BY FORMAT(invoice_date, 'yyyy-MM')
ORDER BY billing_month;

SELECT
    invoice_id,
    CONCAT('INV-', RIGHT('000000' + CAST(invoice_id AS VARCHAR(6)), 6))
        AS formatted_invoice_number,
    subscriber_id,
    due_date,
    amount,
    DATEDIFF(DAY, due_date, @Today) AS days_overdue
FROM invoices
WHERE payment_date IS NULL
AND DATEDIFF(DAY, due_date, @Today) > 15
ORDER BY days_overdue DESC;

SELECT
    s.subscriber_id,
    s.subscriber_name
FROM subscribers s
LEFT JOIN usage_records u
    ON s.subscriber_id = u.subscriber_id
WHERE u.usage_id IS NULL;

SELECT
    s.circle,
    ROUND(
        SUM(i.amount) / COUNT(DISTINCT s.subscriber_id),
        2
    ) AS arpu
FROM subscribers s
JOIN invoices i ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

SELECT
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC;

SELECT TOP 10
    s.subscriber_id,
    s.subscriber_name,
    ROUND(SUM(u.data_used_gb), 2) AS total_data_used_gb
FROM subscribers s
JOIN usage_records u ON s.subscriber_id = u.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_used_gb DESC;

SELECT
    i.invoice_id,
    CONCAT('INV-', RIGHT('000000' + CAST(i.invoice_id AS VARCHAR(6)), 6))
        AS formatted_invoice_number,
    UPPER(s.subscriber_name) AS subscriber_name,
    FORMAT(i.amount, 'N2') AS invoice_amount,
    CASE
        WHEN i.payment_date IS NOT NULL THEN 'PAID'
        WHEN i.due_date < @Today THEN 'OVERDUE'
        WHEN i.due_date = @Today THEN 'DUE TODAY'
        ELSE 'PENDING'
    END AS due_date_status,
    DATEDIFF(DAY, i.due_date, @Today) AS days_from_due_date
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
ORDER BY i.invoice_id;

SELECT
    COUNT(*) AS total_rows_after_left_join,
    COUNT(u.usage_id) AS usage_rows,
    SUM(u.data_used_gb) AS total_data_used_gb,
    AVG(u.data_used_gb) AS average_data_per_usage_row
FROM subscribers s
LEFT JOIN usage_records u
    ON s.subscriber_id = u.subscriber_id;

SELECT
    s.subscriber_id,
    s.subscriber_name,
    COUNT(u.usage_id) AS usage_count,
    SUM(u.data_used_gb) AS total_data_used_gb,
    AVG(u.data_used_gb) AS average_data_used_gb
FROM subscribers s
LEFT JOIN usage_records u
    ON s.subscriber_id = u.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY s.subscriber_id;
