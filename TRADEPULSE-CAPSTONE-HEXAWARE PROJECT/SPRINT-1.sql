
-- =====================================================
-- TRADEPULSE - SPRINT 1 COMPLETE SQL SERVER SCRIPT
-- Database: TradePulseDB_WS
-- =====================================================

-- TASK 1: CREATE DATABASE

USE master;
GO

IF DB_ID('TradePulseDB_WS') IS NOT NULL
BEGIN
    ALTER DATABASE TradePulseDB_WS SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE TradePulseDB_WS;
END;
GO

CREATE DATABASE TradePulseDB_WS;
GO

USE TradePulseDB_WS;
GO


-- TASK 2: CREATE TRADER TABLE

CREATE TABLE Trader_WS (
    TraderID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    AccountBalance DECIMAL(15,2) NOT NULL,
    CONSTRAINT CK_Trader_WS_Balance CHECK (AccountBalance >= 0)
);


-- TASK 3: CREATE INSTRUMENT TABLE

CREATE TABLE Instrument_WS (
    InstrumentID INT IDENTITY(1,1) PRIMARY KEY,
    Symbol NVARCHAR(10) NOT NULL UNIQUE,
    CompanyName NVARCHAR(100) NOT NULL,
    TradingStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Instrument_WS_Status DEFAULT 'Open',
    CONSTRAINT CK_Instrument_WS_Status
        CHECK (TradingStatus IN ('Open', 'Suspended', 'Closed'))
);


-- TASK 4: CREATE ORDER TABLE

CREATE TABLE Order_WS (
    OrderID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TraderID INT NOT NULL,
    InstrumentID INT NOT NULL,
    Side NVARCHAR(4) NOT NULL,
    OrderType NVARCHAR(10) NOT NULL,
    Price DECIMAL(12,4) NOT NULL,
    Quantity INT NOT NULL,
    RemainingQuantity INT NOT NULL,
    SubmittedAt DATETIME2(6) NOT NULL,
    Status NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Order_WS_Status DEFAULT 'Open',

    CONSTRAINT FK_Order_WS_Trader
        FOREIGN KEY (TraderID) REFERENCES Trader_WS(TraderID),

    CONSTRAINT FK_Order_WS_Instrument
        FOREIGN KEY (InstrumentID) REFERENCES Instrument_WS(InstrumentID),

    CONSTRAINT CK_Order_WS_Side
        CHECK (Side IN ('BUY', 'SELL')),

    CONSTRAINT CK_Order_WS_Type
        CHECK (OrderType IN ('LIMIT', 'MARKET')),

    CONSTRAINT CK_Order_WS_Price
        CHECK (Price > 0),

    CONSTRAINT CK_Order_WS_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_Order_WS_Remaining
        CHECK (RemainingQuantity >= 0 AND RemainingQuantity <= Quantity)
);


-- CREATE REQUIRED ORDER BOOK INDEX

CREATE INDEX IX_Order_WS_Book
ON Order_WS (InstrumentID, Side, Price);


-- TASK 5: CREATE TRADE TABLE

CREATE TABLE Trade_WS (
    TradeID BIGINT IDENTITY(1,1) PRIMARY KEY,
    BuyOrderID BIGINT NOT NULL,
    SellOrderID BIGINT NOT NULL,
    InstrumentID INT NOT NULL,
    Price DECIMAL(12,4) NOT NULL,
    Quantity INT NOT NULL,
    ExecutedAt DATETIME2(6) NOT NULL,

    CONSTRAINT FK_Trade_WS_BuyOrder
        FOREIGN KEY (BuyOrderID) REFERENCES Order_WS(OrderID),

    CONSTRAINT FK_Trade_WS_SellOrder
        FOREIGN KEY (SellOrderID) REFERENCES Order_WS(OrderID),

    CONSTRAINT FK_Trade_WS_Instrument
        FOREIGN KEY (InstrumentID) REFERENCES Instrument_WS(InstrumentID),

    CONSTRAINT CK_Trade_WS_Price CHECK (Price > 0),
    CONSTRAINT CK_Trade_WS_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_Trade_WS_Orders CHECK (BuyOrderID <> SellOrderID)
);


-- TASK 6: CREATE PRICE LEVEL TABLE

CREATE TABLE PriceLevel_WS (
    LevelID INT IDENTITY(1,1) PRIMARY KEY,
    InstrumentID INT NOT NULL,
    Side NVARCHAR(4) NOT NULL,
    Price DECIMAL(12,4) NOT NULL,
    TotalQuantity INT NOT NULL,

    CONSTRAINT FK_PriceLevel_WS_Instrument
        FOREIGN KEY (InstrumentID) REFERENCES Instrument_WS(InstrumentID),

    CONSTRAINT CK_PriceLevel_WS_Side
        CHECK (Side IN ('BUY', 'SELL')),

    CONSTRAINT CK_PriceLevel_WS_Price CHECK (Price > 0),
    CONSTRAINT CK_PriceLevel_WS_Quantity CHECK (TotalQuantity > 0)
);


-- TASK 7: INSERT 10 TRADERS

INSERT INTO Trader_WS
(FirstName, LastName, AccountBalance)
VALUES
('Arun', 'Kumar', 50000.00),
('Priya', 'Sharma', 75000.00),
('Rahul', 'Raj', 60000.00),
('Divya', 'Sundar', 85000.00),
('Karthik', 'Ravi', 45000.00),
('Sneha', 'Devi', 90000.00),
('Vijay', 'Anand', 55000.00),
('Meena', 'Lakshmi', 70000.00),
('Sanjay', 'Kumar', 65000.00),
('Anitha', 'Rani', 80000.00);


-- TASK 8: INSERT 10 INSTRUMENTS

INSERT INTO Instrument_WS
(Symbol, CompanyName, TradingStatus)
VALUES
('TCS', 'Tata Consultancy Services', 'Open'),
('INFY', 'Infosys Limited', 'Open'),
('WIPRO', 'Wipro Limited', 'Open'),
('HDFC', 'HDFC Bank', 'Open'),
('ICICI', 'ICICI Bank', 'Open'),
('RELI', 'Reliance Industries', 'Open'),
('TATA', 'Tata Motors', 'Open'),
('ITC', 'ITC Limited', 'Open'),
('SBIN', 'State Bank of India', 'Open'),
('AIRTEL', 'Bharti Airtel', 'Open');


-- TASK 9: INSERT 200 ORDERS

;WITH Numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM Numbers
    WHERE n < 200
)
INSERT INTO Order_WS
(TraderID, InstrumentID, Side, OrderType, Price,
 Quantity, RemainingQuantity, SubmittedAt, Status)
SELECT
    1 + ((n - 1) % 10),
    1 + ((n - 1) / 2 % 10),
    CASE WHEN n % 2 = 1 THEN 'BUY' ELSE 'SELL' END,
    'LIMIT',
    100.0000 + (n % 50),
    10,
    10,
    DATEADD(MICROSECOND, n, SYSUTCDATETIME()),
    'Open'
FROM Numbers
OPTION (MAXRECURSION 200);


-- TASK 10: INSERT 10 TRADES

INSERT INTO Trade_WS
(BuyOrderID, SellOrderID, InstrumentID, Price, Quantity, ExecutedAt)
VALUES
(1, 2, 1, 101.0000, 5, SYSUTCDATETIME()),
(3, 4, 2, 102.0000, 5, SYSUTCDATETIME()),
(5, 6, 3, 103.0000, 5, SYSUTCDATETIME()),
(7, 8, 4, 104.0000, 5, SYSUTCDATETIME()),
(9, 10, 5, 105.0000, 5, SYSUTCDATETIME()),
(11, 12, 6, 106.0000, 5, SYSUTCDATETIME()),
(13, 14, 7, 107.0000, 5, SYSUTCDATETIME()),
(15, 16, 8, 108.0000, 5, SYSUTCDATETIME()),
(17, 18, 9, 109.0000, 5, SYSUTCDATETIME()),
(19, 20, 10, 110.0000, 5, SYSUTCDATETIME());


-- TASK 11: INSERT 10 PRICE LEVELS

INSERT INTO PriceLevel_WS
(InstrumentID, Side, Price, TotalQuantity)
VALUES
(1, 'BUY', 150.0000, 100),
(2, 'SELL', 250.0000, 150),
(3, 'BUY', 350.0000, 200),
(4, 'SELL', 450.0000, 120),
(5, 'BUY', 550.0000, 180),
(6, 'SELL', 650.0000, 220),
(7, 'BUY', 750.0000, 130),
(8, 'SELL', 850.0000, 160),
(9, 'BUY', 950.0000, 190),
(10, 'SELL', 1050.0000, 140);


-- TASK 12: CONSTRAINT VALIDATION
-- UNIQUE: valid new symbol

INSERT INTO Instrument_WS (Symbol, CompanyName)
VALUES ('VALID1', 'Unique Test Company');

DELETE FROM Instrument_WS WHERE Symbol = 'VALID1';


-- UNIQUE: invalid duplicate symbol

BEGIN TRY
    INSERT INTO Instrument_WS (Symbol, CompanyName)
    VALUES ('TCS', 'Duplicate Test Company');
    PRINT 'ERROR: Duplicate symbol was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Duplicate symbol rejected by UNIQUE constraint.';
END CATCH;


-- CHECK: valid balance

INSERT INTO Trader_WS (FirstName, LastName, AccountBalance)
VALUES ('Valid', 'Balance', 1000.00);

DELETE FROM Trader_WS WHERE FirstName = 'Valid' AND LastName = 'Balance';


-- CHECK: invalid negative balance

BEGIN TRY
    INSERT INTO Trader_WS (FirstName, LastName, AccountBalance)
    VALUES ('Invalid', 'Balance', -100.00);
    PRINT 'ERROR: Invalid balance was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Negative balance rejected by CHECK constraint.';
END CATCH;


-- DEFAULT: insert without TradingStatus

INSERT INTO Instrument_WS (Symbol, CompanyName)
VALUES ('DEFAULT1', 'Default Test Company');

SELECT Symbol, TradingStatus AS DefaultStatus
FROM Instrument_WS
WHERE Symbol = 'DEFAULT1';

DELETE FROM Instrument_WS WHERE Symbol = 'DEFAULT1';


-- CHECK: invalid TradingStatus

BEGIN TRY
    INSERT INTO Instrument_WS (Symbol, CompanyName, TradingStatus)
    VALUES ('INVALID1', 'Invalid Status Company', 'Unknown');
    PRINT 'ERROR: Invalid status was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid status rejected by CHECK constraint.';
END CATCH;


-- FOREIGN KEY: valid reference

INSERT INTO Order_WS
(TraderID, InstrumentID, Side, OrderType, Price,
 Quantity, RemainingQuantity, SubmittedAt)
VALUES
(1, 1, 'BUY', 'LIMIT', 150.0000, 5, 5, SYSUTCDATETIME());

DELETE FROM Order_WS
WHERE TraderID = 1 AND InstrumentID = 1
AND Price = 150.0000 AND Quantity = 5;


-- FOREIGN KEY: invalid TraderID

BEGIN TRY
    INSERT INTO Order_WS
    (TraderID, InstrumentID, Side, OrderType, Price,
     Quantity, RemainingQuantity, SubmittedAt)
    VALUES
    (999, 1, 'BUY', 'LIMIT', 150.0000, 5, 5, SYSUTCDATETIME());

    PRINT 'ERROR: Invalid foreign key was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid TraderID rejected by FOREIGN KEY constraint.';
END CATCH;


-- PRIMARY KEY: invalid duplicate ID

BEGIN TRY
    SET IDENTITY_INSERT Trader_WS ON;

    INSERT INTO Trader_WS
    (TraderID, FirstName, LastName, AccountBalance)
    VALUES
    (1, 'Duplicate', 'PrimaryKey', 1000.00);

    SET IDENTITY_INSERT Trader_WS OFF;
    PRINT 'ERROR: Duplicate primary key was accepted.';
END TRY
BEGIN CATCH
    SET IDENTITY_INSERT Trader_WS OFF;
    PRINT 'PASS: Duplicate primary key rejected.';
END CATCH;


-- TASK 13: FINAL RECORD COUNT VERIFICATION

SELECT 'Trader_WS' AS TableName, COUNT(*) AS TotalRows
FROM Trader_WS
UNION ALL
SELECT 'Instrument_WS', COUNT(*) FROM Instrument_WS
UNION ALL
SELECT 'Order_WS', COUNT(*) FROM Order_WS
UNION ALL
SELECT 'Trade_WS', COUNT(*) FROM Trade_WS
UNION ALL
SELECT 'PriceLevel_WS', COUNT(*) FROM PriceLevel_WS;


-- TASK 14: DISPLAY ALL TABLES

SELECT * FROM Trader_WS;
SELECT * FROM Instrument_WS;
SELECT * FROM Order_WS;
SELECT * FROM Trade_WS;
SELECT * FROM PriceLevel_WS;


-- TASK 15: VERIFY TABLE STRUCTURE

EXEC sp_help 'Trader_WS';
EXEC sp_help 'Instrument_WS';
EXEC sp_help 'Order_WS';
EXEC sp_help 'Trade_WS';
EXEC sp_help 'PriceLevel_WS';


-- TASK 16: VERIFY FOREIGN KEY RELATIONSHIPS

SELECT
    OBJECT_NAME(parent_object_id) AS ChildTable,
    name AS ForeignKeyName,
    OBJECT_NAME(referenced_object_id) AS ParentTable
FROM sys.foreign_keys
WHERE parent_object_id IN (
    OBJECT_ID('Trader_WS'),
    OBJECT_ID('Instrument_WS'),
    OBJECT_ID('Order_WS'),
    OBJECT_ID('Trade_WS'),
    OBJECT_ID('PriceLevel_WS')
);

PRINT 'TRADEPULSE SPRINT 1 DATABASE SCRIPT COMPLETED.';
