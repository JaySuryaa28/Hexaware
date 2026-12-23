
IF DB_ID('BankLoanSet2DB') IS NULL
BEGIN
    CREATE DATABASE BankLoanSet2DB;
END;
GO

USE BankLoanSet2DB;
GO

DROP TABLE IF EXISTS guarantors;
DROP TABLE IF EXISTS repayments;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS branches;
GO

CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    branch_id INT,
    loan_amount DECIMAL(12,2),
    loan_date DATE,
    total_installments INT,
    paid_installments INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE repayments (
    repayment_id INT PRIMARY KEY,
    loan_id INT,
    repayment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

CREATE TABLE guarantors (
    guarantor_id INT PRIMARY KEY,
    loan_id INT,
    customer_id INT,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO branches VALUES
(1,'Chennai Main','Chennai'),
(2,'Coimbatore Branch','Coimbatore'),
(3,'Madurai Branch','Madurai'),
(4,'Salem Branch','Salem');

INSERT INTO customers VALUES
(101,'Arun Kumar','Chennai'),
(102,'Priya Sharma','Coimbatore'),
(103,'Rahul Raj','Madurai'),
(104,'Divya Sri','Salem'),
(105,'Karthik Raja','Chennai'),
(106,'Meena Devi','Coimbatore');

INSERT INTO loans VALUES
(1001,101,1,500000,'2025-01-10',12,7),
(1002,101,2,300000,'2025-03-15',12,5),
(1003,102,2,700000,'2025-02-01',12,8),
(1004,103,3,400000,'2025-04-10',10,4),
(1005,104,1,250000,'2025-05-20',12,3),
(1006,105,3,900000,'2025-06-15',15,12),
(1007,106,2,350000,'2025-07-01',10,6),
(1008,103,1,600000,'2025-08-10',12,9);

INSERT INTO repayments VALUES
(1,1001,'2026-11-01',10000),
(2,1001,'2026-10-01',10000),
(3,1002,'2026-11-15',12000),
(4,1003,'2026-11-20',15000),
(5,1004,'2026-08-01',10000),
(6,1005,'2026-07-01',8000),
(7,1006,'2026-11-25',20000),
(8,1007,'2026-10-10',9000),
(9,1008,'2026-06-01',15000);
 
INSERT INTO guarantors VALUES
(1,1001,102),
(2,1002,103),
(3,1003,101),
(4,1004,105),
(5,1005,101),
(6,1006,104),
(7,1007,103),
(8,1008,106);
GO

-- 1. Loans with more than 3 pending installments

SELECT
    l.loan_id,
    c.customer_name,
    b.branch_name,
    l.loan_amount,
    l.total_installments,
    l.paid_installments,
    (l.total_installments - l.paid_installments) AS pending_installments
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b ON l.branch_id = b.branch_id
WHERE (l.total_installments - l.paid_installments) > 3;


-- 2. Customers who have loans in more than one branch

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;


-- 3. Borrowers and their guarantors

SELECT
    c.customer_name AS borrower,
    g.customer_name AS guarantor
FROM guarantors gt
INNER JOIN loans l ON gt.loan_id = l.loan_id
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN customers g ON gt.customer_id = g.customer_id
WHERE c.customer_id <> gt.customer_id;


-- 4. Branches with no loans

SELECT
    b.branch_id,
    b.branch_name
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;


-- 5. Loan details with customer and branch information

SELECT
    l.loan_id,
    c.customer_name,
    b.branch_name,
    l.loan_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b ON l.branch_id = b.branch_id;


-- 6. Customers with their loans and repayment details

SELECT
    c.customer_name,
    l.loan_id,
    r.repayment_date,
    r.amount
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
LEFT JOIN repayments r ON l.loan_id = r.loan_id;


-- 7. Total loan amount for each branch

SELECT
    b.branch_name,
    SUM(l.loan_amount) AS total_loan_amount
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name;


-- 8. Number of loans and total loan amount per customer

SELECT
    c.customer_name,
    COUNT(l.loan_id) AS loan_count,
    SUM(l.loan_amount) AS total_loan_amount
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_loan_amount DESC;


-- 9. Loans with amount above the overall average

SELECT
    l.loan_id,
    c.customer_name,
    l.loan_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
WHERE l.loan_amount > (
    SELECT AVG(loan_amount)
    FROM loans
);


-- 10. Highest loan amount in each branch

SELECT
    b.branch_name,
    MAX(l.loan_amount) AS highest_loan
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name;


-- 11. Customers whose total loan exposure is above average branch loan total

SELECT
    c.customer_id,
    c.customer_name,
    SUM(l.loan_amount) AS total_exposure
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(l.loan_amount) > (
    SELECT AVG(branch_total)
    FROM (
        SELECT SUM(loan_amount) AS branch_total
        FROM loans
        GROUP BY branch_id
    ) AS branch_average
);


-- 12. Customers and loans with repayments in the last 60 days

SELECT
    c.customer_id,
    c.customer_name,
    l.loan_id
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
WHERE EXISTS (
    SELECT 1
    FROM repayments r
    WHERE r.loan_id = l.loan_id
    AND r.repayment_date >= DATEADD(DAY, -60, CAST(GETDATE() AS DATE))
);


-- 13. Customers and loans without repayments in the last 60 days

SELECT
    c.customer_id,
    c.customer_name,
    l.loan_id
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM repayments r
    WHERE r.loan_id = l.loan_id
    AND r.repayment_date >= DATEADD(DAY, -60, CAST(GETDATE() AS DATE))
);


-- 14. Branches whose highest loan is above the average branch maximum

SELECT
    b.branch_name,
    MAX(l.loan_amount) AS highest_loan
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.loan_amount) > (
    SELECT AVG(branch_maximum)
    FROM (
        SELECT MAX(loan_amount) AS branch_maximum
        FROM loans
        GROUP BY branch_id
    ) AS branch_maximums
);
