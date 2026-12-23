
IF DB_ID('BankBranchDB_Task1') IS NULL
    CREATE DATABASE BankBranchDB_Task1;
GO

USE BankBranchDB_Task1;
GO

DROP TABLE IF EXISTS Transactions_T1;
DROP TABLE IF EXISTS Accounts_T1;
DROP TABLE IF EXISTS AccountTypes_T1;
DROP TABLE IF EXISTS Managers_T1;
DROP TABLE IF EXISTS Branches_T1;
DROP TABLE IF EXISTS Customers_T1;
GO

CREATE TABLE Customers_T1 (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Branches_T1 (
    BranchID INT PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL
);

CREATE TABLE Managers_T1 (
    ManagerID INT PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL,
    BranchID INT NOT NULL,
    FOREIGN KEY (BranchID)
        REFERENCES Branches_T1(BranchID)
);

CREATE TABLE AccountTypes_T1 (
    AccountTypeID INT PRIMARY KEY,
    AccountTypeName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Accounts_T1 (
    AccountID INT PRIMARY KEY,
    AccountNumber VARCHAR(30) NOT NULL UNIQUE,
    CustomerID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,
    Balance DECIMAL(12,2) NOT NULL CHECK (Balance >= 0),
    OpenedDate DATE NOT NULL,

    FOREIGN KEY (CustomerID)
        REFERENCES Customers_T1(CustomerID),

    FOREIGN KEY (AccountTypeID)
        REFERENCES AccountTypes_T1(AccountTypeID),

    FOREIGN KEY (BranchID)
        REFERENCES Branches_T1(BranchID),

    FOREIGN KEY (ManagerID)
        REFERENCES Managers_T1(ManagerID)
);

CREATE TABLE Transactions_T1 (
    TransactionID INT PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionText VARCHAR(255) NOT NULL,
    TransactionDate DATETIME NOT NULL,

    FOREIGN KEY (AccountID)
        REFERENCES Accounts_T1(AccountID)
);
GO

INSERT INTO Customers_T1 VALUES
(1, 'Arun Kumar', 'Coimbatore'),
(2, 'Priya Sharma', 'Chennai'),
(3, 'Rahul Raj', 'Madurai');

INSERT INTO Branches_T1 VALUES
(1, 'Coimbatore Main'),
(2, 'Chennai Central');

INSERT INTO Managers_T1 VALUES
(1, 'Karthik', 1),
(2, 'Divya', 2);

INSERT INTO AccountTypes_T1 VALUES
(1, 'Savings'),
(2, 'Current'),
(3, 'Fixed Deposit');

INSERT INTO Accounts_T1 VALUES
(1, 'T1ACC1001', 1, 1, 1, 1, 25000, '2026-07-10'),
(2, 'T1ACC1002', 2, 2, 2, 2, 50000, '2026-08-15'),
(3, 'T1ACC1003', 3, 1, 1, 1, 35000, '2026-09-20');

INSERT INTO Transactions_T1 VALUES
(1, 1, 'Cash Deposit', '2026-12-01 10:00:00'),
(2, 1, 'ATM Withdrawal', '2026-12-02 11:30:00'),
(3, 2, 'Online Transfer', '2026-12-03 12:00:00'),
(4, 3, 'Cash Deposit', '2026-12-04 09:30:00');

SELECT * FROM Customers_T1;
SELECT * FROM Branches_T1;
SELECT * FROM Managers_T1;
SELECT * FROM AccountTypes_T1;
SELECT * FROM Accounts_T1;
SELECT * FROM Transactions_T1;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'BankBranchDB_Task1'
AND REFERENCED_TABLE_NAME IS NOT NULL;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'BankBranchDB_Task1'
AND TABLE_NAME = 'Accounts_T1';
