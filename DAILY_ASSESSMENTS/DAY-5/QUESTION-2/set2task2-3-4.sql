
IF DB_ID('BankBranchDB') IS NULL
    CREATE DATABASE BankBranchDB;
GO

USE BankBranchDB;
GO

DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS Accounts;
DROP TABLE IF EXISTS Managers;
DROP TABLE IF EXISTS AccountTypes;
DROP TABLE IF EXISTS Branches;
DROP TABLE IF EXISTS Customers;
GO

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Branches (
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Managers (
    ManagerID INT IDENTITY(1,1) PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL,
    BranchID INT NOT NULL,
    FOREIGN KEY (BranchID)
        REFERENCES Branches(BranchID)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);

CREATE TABLE AccountTypes (
    AccountTypeID INT IDENTITY(1,1) PRIMARY KEY,
    AccountTypeName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Accounts (
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    AccountNumber VARCHAR(20) NOT NULL UNIQUE,
    CustomerID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,
    Balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    OpenedDate DATE NOT NULL,

    FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID)
        ON UPDATE CASCADE ON DELETE NO ACTION,

    FOREIGN KEY (AccountTypeID)
        REFERENCES AccountTypes(AccountTypeID)
        ON UPDATE CASCADE ON DELETE NO ACTION,

    FOREIGN KEY (BranchID)
        REFERENCES Branches(BranchID)
        ON UPDATE CASCADE ON DELETE NO ACTION,

    FOREIGN KEY (ManagerID)
        REFERENCES Managers(ManagerID)
        ON UPDATE CASCADE ON DELETE NO ACTION,

    CHECK (Balance >= 0)
);

CREATE TABLE Transactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionText VARCHAR(255) NOT NULL,
    TransactionDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (AccountID)
        REFERENCES Accounts(AccountID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

INSERT INTO Customers (CustomerName, Address) VALUES
('Arun Kumar', 'Coimbatore'),
('Priya Sharma', 'Chennai'),
('Rahul Raj', 'Bangalore'),
('Divya Devi', 'Madurai'),
('Karthik S', 'Salem'),
('Meena R', 'Erode'),
('Vijay Kumar', 'Trichy'),
('Anitha M', 'Tiruppur'),
('Suresh B', 'Chennai'),
('Lakshmi P', 'Coimbatore');

INSERT INTO Branches (BranchName) VALUES
('Coimbatore Main Branch'),
('Chennai Central Branch'),
('Bangalore Branch'),
('Madurai Branch'),
('Salem Branch');

INSERT INTO Managers (ManagerName, BranchID) VALUES
('Ramesh', 1),
('Suresh', 2),
('Kavitha', 3),
('Priya', 4),
('Arun', 5);

INSERT INTO AccountTypes (AccountTypeName) VALUES
('Savings'),
('Current'),
('Salary'),
('Fixed Deposit');

INSERT INTO Accounts
(AccountNumber, CustomerID, AccountTypeID, BranchID, ManagerID, Balance, OpenedDate)
VALUES
('ACC1001', 1, 1, 1, 1, 25000.00, '2026-07-05'),
('ACC1002', 2, 2, 2, 2, 75000.00, '2026-07-15'),
('ACC1003', 3, 1, 3, 3, 18000.00, '2026-08-10'),
('ACC1004', 4, 3, 4, 4, 32000.00, '2026-08-20'),
('ACC1005', 5, 1, 5, 5, 50000.00, '2026-09-01'),
('ACC1006', 6, 2, 1, 1, 95000.00, '2026-09-12'),
('ACC1007', 7, 1, 2, 2, 12000.00, '2026-10-05'),
('ACC1008', 8, 4, 3, 3, 100000.00, '2026-10-15'),
('ACC1009', 9, 1, 4, 4, 45000.00, '2026-11-10'),
('ACC1010', 10, 3, 5, 5, 28000.00, '2026-11-20');

INSERT INTO Transactions (AccountID, TransactionText, TransactionDate) VALUES
(1, 'ATM Cash Withdrawal', '2026-12-01 10:30:00'),
(2, 'Online Fund Transfer', '2026-12-02 11:00:00'),
(3, 'Salary Credit', '2026-12-03 09:15:00'),
(4, 'UPI Payment', '2026-12-04 12:30:00'),
(5, 'Cash Deposit', '2026-12-05 14:00:00'),
(6, 'Cheque Payment', '2026-12-06 15:20:00'),
(7, 'ATM Withdrawal', '2026-12-07 16:00:00'),
(8, 'Fixed Deposit Created', '2026-12-08 10:00:00'),
(9, 'Online Shopping Payment', '2026-12-09 18:30:00'),
(10, 'Electricity Bill Payment', '2026-12-10 19:00:00');

SELECT * FROM Customers;
SELECT * FROM Branches;
SELECT * FROM Managers;
SELECT * FROM AccountTypes;
SELECT * FROM Accounts;
SELECT * FROM Transactions;

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRecords FROM Customers
UNION ALL
SELECT 'Branches', COUNT(*) FROM Branches
UNION ALL
SELECT 'Managers', COUNT(*) FROM Managers
UNION ALL
SELECT 'AccountTypes', COUNT(*) FROM AccountTypes
UNION ALL
SELECT 'Accounts', COUNT(*) FROM Accounts
UNION ALL
SELECT 'Transactions', COUNT(*) FROM Transactions;

CREATE TABLE TestIdentity (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    TestName VARCHAR(50) NOT NULL
);

INSERT INTO TestIdentity (TestName) VALUES
('Record One'),
('Record Two'),
('Record Three');

SELECT * FROM TestIdentity;

DELETE FROM TestIdentity WHERE ID = 2;

SELECT * FROM TestIdentity;

INSERT INTO TestIdentity (TestName)
VALUES ('Record After Delete');

SELECT * FROM TestIdentity;

BEGIN TRANSACTION;

DELETE FROM TestIdentity WHERE ID = 1;

SELECT * FROM TestIdentity;

ROLLBACK TRANSACTION;

SELECT * FROM TestIdentity;

TRUNCATE TABLE TestIdentity;

SELECT * FROM TestIdentity;

INSERT INTO TestIdentity (TestName)
VALUES ('Record After Truncate');

SELECT * FROM TestIdentity;

DROP TABLE TestIdentity;

SELECT 'TestIdentity table has been dropped' AS Result;

SELECT * FROM Accounts WHERE AccountID = 1;

UPDATE Accounts
SET Balance = 30000.00
WHERE AccountID = 1;

SELECT * FROM Accounts WHERE AccountID = 1;

SELECT * FROM Accounts WHERE AccountID = 10;

DELETE FROM Accounts
WHERE AccountID = 10;

SELECT * FROM Accounts WHERE AccountID = 10;

SELECT * FROM Transactions WHERE AccountID = 10;

SELECT * FROM Accounts
WHERE OpenedDate BETWEEN '2026-07-01' AND '2026-09-30'
AND Balance > 20000;

SELECT * FROM Accounts
WHERE AccountTypeID = 1
AND Balance > 20000;

SELECT * FROM Accounts
WHERE BranchID = 1
OR BranchID = 2;

SELECT * FROM Accounts
WHERE AccountTypeID IN (1, 3);

SELECT * FROM Accounts
WHERE Balance BETWEEN 20000 AND 80000;

SELECT
    A.AccountID,
    A.AccountNumber,
    C.CustomerName,
    C.Address,
    AT.AccountTypeName,
    B.BranchName,
    M.ManagerName,
    A.Balance,
    A.OpenedDate
FROM Accounts A
JOIN Customers C ON A.CustomerID = C.CustomerID
JOIN AccountTypes AT ON A.AccountTypeID = AT.AccountTypeID
JOIN Branches B ON A.BranchID = B.BranchID
JOIN Managers M ON A.ManagerID = M.ManagerID;

SELECT * FROM Customers;
SELECT * FROM Branches;
SELECT * FROM Managers;
SELECT * FROM AccountTypes;
SELECT * FROM Accounts;
SELECT * FROM Transactions;
