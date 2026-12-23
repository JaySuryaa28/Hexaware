
IF DB_ID('InsuranceSet2DB') IS NULL
    CREATE DATABASE InsuranceSet2DB;
GO

USE InsuranceSet2DB;
GO

DROP TABLE IF EXISTS claims;
DROP TABLE IF EXISTS premiums;
DROP TABLE IF EXISTS policies;
DROP TABLE IF EXISTS insurance_products;
DROP TABLE IF EXISTS agents;
DROP TABLE IF EXISTS customers;
GO

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    date_of_birth DATE,
    city VARCHAR(50)
);

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE insurance_products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100)
);

CREATE TABLE policies (
    policy_id INT PRIMARY KEY,
    policy_number VARCHAR(30),
    customer_id INT,
    agent_id INT,
    product_id INT,
    start_date DATE,
    expiry_date DATE,
    premium_amount DECIMAL(12,2),
    policy_status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id),
    FOREIGN KEY (product_id) REFERENCES insurance_products(product_id)
);

CREATE TABLE premiums (
    premium_id INT PRIMARY KEY,
    policy_id INT,
    payment_date DATE,
    amount DECIMAL(12,2),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    policy_id INT,
    claim_date DATE,
    settlement_date DATE,
    claim_amount DECIMAL(12,2),
    damage_category VARCHAR(50),
    claim_status VARCHAR(30),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);
GO

INSERT INTO customers VALUES
(1,'Arun Kumar','1990-05-12','Chennai'),
(2,'Priya Sharma','1985-08-20','Coimbatore'),
(3,'Rahul Raj','1975-03-15','Madurai'),
(4,'Divya Sri','1998-11-10','Salem'),
(5,'Karthik Raja','1965-07-25','Chennai'),
(6,'Meena Devi','2000-01-05','Coimbatore');

INSERT INTO agents VALUES
(101,'Suresh','Chennai'),
(102,'Ramesh','Coimbatore'),
(103,'Kumar','Madurai'),
(104,'Priya','Salem'),
(105,'Vijay','Chennai');

INSERT INTO insurance_products VALUES
(201,'Health Insurance'),
(202,'Life Insurance'),
(203,'Vehicle Insurance'),
(204,'Travel Insurance');

INSERT INTO policies VALUES
(1001,'POL20260001',1,101,201,'2026-01-01','2027-01-01',15000,'Active'),
(1002,'POL20260002',1,101,202,'2026-02-01','2027-02-01',20000,'Active'),
(1003,'POL20260003',2,102,201,'2025-06-01','2026-12-25',12000,'Active'),
(1004,'POL20260004',2,102,203,'2026-03-01','2027-03-01',10000,'Active'),
(1005,'POL20260005',3,103,203,'2025-01-01','2026-12-28',18000,'Active'),
(1006,'POL20260006',4,104,204,'2026-04-01','2027-04-01',8000,'Active'),
(1007,'POL20260007',5,105,201,'2025-05-01','2026-12-22',25000,'Active'),
(1008,'POL20260008',5,105,202,'2026-05-01','2027-05-01',30000,'Active'),
(1009,'POL20260009',6,103,204,'2026-06-01','2027-06-01',6000,'Active'),
(1010,'POL20260010',3,101,201,'2025-01-01','2025-12-31',14000,'Expired');

INSERT INTO premiums VALUES
(1,1001,'2026-01-05',15000),
(2,1002,'2026-02-05',20000),
(3,1003,'2026-06-05',12000),
(4,1004,'2026-03-05',10000),
(5,1005,'2026-01-10',18000),
(6,1006,'2026-04-05',8000),
(7,1007,'2026-05-05',25000),
(8,1008,'2026-05-10',30000),
(9,1009,'2026-06-05',6000),
(10,1010,'2025-01-05',14000);

INSERT INTO claims VALUES
(501,1001,'2026-02-10','2026-02-20',5000,'Hospitalization','Settled'),
(502,1003,'2026-07-10','2026-07-25',8000,'Medical','Settled'),
(503,1004,'2026-04-10',NULL,4000,'Accident','Pending'),
(504,1005,'2026-02-15','2026-03-05',12000,'Vehicle Damage','Settled'),
(505,1007,'2026-06-10',NULL,10000,'Hospitalization','Pending'),
(506,1008,'2026-07-01','2026-07-15',6000,'Medical','Settled');
GO

DECLARE @Today DATE = CAST(GETDATE() AS DATE);

SELECT
    policy_id,
    policy_number,
    expiry_date,
    DATEDIFF(DAY, @Today, expiry_date) AS days_remaining
FROM policies
WHERE expiry_date BETWEEN @Today AND DATEADD(DAY, 30, @Today)
ORDER BY expiry_date;

SELECT
    ip.product_name,
    ROUND(SUM(pr.amount),2) AS total_premium_collected
FROM insurance_products ip
JOIN policies p ON ip.product_id = p.product_id
JOIN premiums pr ON p.policy_id = pr.policy_id
GROUP BY ip.product_id, ip.product_name
ORDER BY total_premium_collected DESC;

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(p.policy_id) AS active_policy_count
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
WHERE p.policy_status = 'Active'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;

SELECT
    ip.product_name,
    COALESCE(cl.total_claim_amount, 0) AS total_claim_amount,
    COALESCE(pr.total_premium, 0) AS total_premium,
    ROUND(
        COALESCE(cl.total_claim_amount, 0) * 100.0 /
        NULLIF(pr.total_premium, 0),
        2
    ) AS claim_ratio_percentage
FROM insurance_products ip
LEFT JOIN (
    SELECT
        p.product_id,
        SUM(pr.amount) AS total_premium
    FROM policies p
    JOIN premiums pr ON p.policy_id = pr.policy_id
    GROUP BY p.product_id
) pr ON ip.product_id = pr.product_id
LEFT JOIN (
    SELECT
        p.product_id,
        SUM(cl.claim_amount) AS total_claim_amount
    FROM policies p
    JOIN claims cl ON p.policy_id = cl.policy_id
    GROUP BY p.product_id
) cl ON ip.product_id = cl.product_id
ORDER BY claim_ratio_percentage DESC;

SELECT
    p.policy_id,
    p.policy_number,
    c.customer_name,
    ip.product_name
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN insurance_products ip ON p.product_id = ip.product_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;

WITH CustomerAge AS (
    SELECT
        c.customer_id,
        c.date_of_birth,
        DATEDIFF(YEAR, c.date_of_birth, @Today)
        - CASE
            WHEN DATEADD(
                YEAR,
                DATEDIFF(YEAR, c.date_of_birth, @Today),
                c.date_of_birth
            ) > @Today THEN 1
            ELSE 0
          END AS customer_age,
        p.premium_amount
    FROM customers c
    JOIN policies p ON c.customer_id = p.customer_id
)
SELECT
    CASE
        WHEN customer_age < 25 THEN 'Below 25'
        WHEN customer_age BETWEEN 25 AND 40 THEN '25-40'
        WHEN customer_age BETWEEN 41 AND 60 THEN '41-60'
        ELSE 'Above 60'
    END AS age_band,
    ROUND(AVG(premium_amount),2) AS average_premium
FROM CustomerAge
GROUP BY
    CASE
        WHEN customer_age < 25 THEN 'Below 25'
        WHEN customer_age BETWEEN 25 AND 40 THEN '25-40'
        WHEN customer_age BETWEEN 41 AND 60 THEN '41-60'
        ELSE 'Above 60'
    END
ORDER BY MIN(customer_age);

SELECT
    FORMAT(start_date, 'yyyy-MM') AS policy_month,
    COUNT(*) AS new_policy_count
FROM policies
GROUP BY FORMAT(start_date, 'yyyy-MM')
ORDER BY policy_month;

SELECT TOP 5
    a.agent_id,
    a.agent_name,
    ROUND(SUM(pr.amount),2) AS total_premium_collected
FROM agents a
JOIN policies p ON a.agent_id = p.agent_id
JOIN premiums pr ON p.policy_id = pr.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium_collected DESC;

SELECT
    policy_id,
    CONCAT('POL-', RIGHT(policy_number, 4)) AS masked_policy_number,
    UPPER(policy_status) AS policy_status,
    start_date,
    expiry_date,
    DATEDIFF(DAY, start_date, expiry_date) AS policy_duration_days,
    CASE
        WHEN expiry_date < @Today THEN 'Expired'
        WHEN expiry_date <= DATEADD(DAY, 30, @Today) THEN 'Expiring Soon'
        ELSE 'Active'
    END AS expiry_status,
    FORMAT(premium_amount, 'N2') AS formatted_premium
FROM policies
ORDER BY policy_id;

SELECT
    COUNT(*) AS total_policies,
    COUNT(expiry_date) AS policies_with_expiry_date,
    AVG(premium_amount) AS average_premium
FROM policies;

SELECT
    p.policy_id,
    p.policy_number,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM claims cl
            WHERE cl.policy_id = p.policy_id
        ) THEN 'Claim Exists'
        ELSE 'No Claim'
    END AS claim_information
FROM policies p
ORDER BY p.policy_id;
