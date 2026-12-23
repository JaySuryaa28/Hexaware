
IF DB_ID('RetailInventoryDB') IS NULL
    CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Warehouses;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS Categories;
GO

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    SupplierPhone VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE Warehouses (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Products (
    SKU VARCHAR(20) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    Discontinued BIT NOT NULL DEFAULT 0,
    FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
        ON UPDATE CASCADE
        ON DELETE NO ACTION,
    FOREIGN KEY (SupplierID)
        REFERENCES Suppliers(SupplierID)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);

CREATE TABLE Inventory (
    SKU VARCHAR(20) NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 10,
    PRIMARY KEY (SKU, WarehouseID),
    FOREIGN KEY (SKU)
        REFERENCES Products(SKU)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (WarehouseID)
        REFERENCES Warehouses(WarehouseID)
        ON UPDATE CASCADE
        ON DELETE NO ACTION,
    CHECK (Quantity >= 0),
    CHECK (ReorderLevel >= 0)
);
GO

INSERT INTO Categories (CategoryName) VALUES
('Electronics'),
('Furniture'),
('Clothing'),
('Groceries'),
('Books'),
('Sports'),
('Kitchen'),
('Beauty'),
('Toys'),
('Stationery');

INSERT INTO Suppliers (SupplierName, SupplierPhone) VALUES
('ABC Suppliers', '9876500001'),
('Global Traders', '9876500002'),
('Prime Distributors', '9876500003'),
('Smart Wholesale', '9876500004'),
('City Suppliers', '9876500005'),
('Best Products', '9876500006'),
('National Traders', '9876500007'),
('Royal Suppliers', '9876500008'),
('Modern Distributors', '9876500009'),
('Star Wholesale', '9876500010');

INSERT INTO Warehouses (WarehouseName) VALUES
('Chennai Warehouse'),
('Coimbatore Warehouse'),
('Bangalore Warehouse'),
('Mumbai Warehouse'),
('Delhi Warehouse'),
('Hyderabad Warehouse'),
('Pune Warehouse'),
('Kochi Warehouse'),
('Madurai Warehouse'),
('Salem Warehouse');

INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID, Discontinued) VALUES
('SKU001', 'Laptop', 1, 1, 0),
('SKU002', 'Office Chair', 2, 2, 0),
('SKU003', 'Cotton Shirt', 3, 3, 0),
('SKU004', 'Rice Bag', 4, 4, 0),
('SKU005', 'Python Book', 5, 5, 0),
('SKU006', 'Football', 6, 6, 0),
('SKU007', 'Mixer Grinder', 7, 7, 0),
('SKU008', 'Face Cream', 8, 8, 0),
('SKU009', 'Toy Car', 9, 9, 0),
('SKU010', 'Notebook', 10, 10, 1);

INSERT INTO Inventory (SKU, WarehouseID, Quantity, ReorderLevel) VALUES
('SKU001', 1, 50, 10),
('SKU002', 2, 30, 5),
('SKU003', 3, 100, 20),
('SKU004', 4, 200, 50),
('SKU005', 5, 40, 10),
('SKU006', 6, 60, 15),
('SKU007', 7, 25, 5),
('SKU008', 8, 80, 20),
('SKU009', 9, 45, 10),
('SKU010', 10, 70, 15);

SELECT * FROM Categories;
SELECT * FROM Suppliers;
SELECT * FROM Warehouses;
SELECT * FROM Products;
SELECT * FROM Inventory;

SELECT 'Categories' AS TableName, COUNT(*) AS TotalRecords FROM Categories
UNION ALL
SELECT 'Suppliers', COUNT(*) FROM Suppliers
UNION ALL
SELECT 'Warehouses', COUNT(*) FROM Warehouses
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Inventory', COUNT(*) FROM Inventory;

INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID)
VALUES ('SKU001', 'Duplicate Laptop', 1, 1);

INSERT INTO Products (SKU, ProductName, CategoryID, SupplierID)
VALUES ('SKU011', 'Gaming Mouse', 999, 1);

INSERT INTO Inventory (SKU, WarehouseID, Quantity, ReorderLevel)
VALUES ('SKU001', 2, -50, 10);

INSERT INTO Suppliers (SupplierName, SupplierPhone)
VALUES (NULL, '9876500099');

SELECT * FROM Suppliers
WHERE SupplierID = 1;

UPDATE Suppliers
SET SupplierPhone = '9000000001'
WHERE SupplierID = 1;

SELECT * FROM Suppliers
WHERE SupplierID = 1;

SELECT * FROM Products
WHERE Discontinued = 1;

SELECT * FROM Inventory
WHERE SKU IN (
    SELECT SKU
    FROM Products
    WHERE Discontinued = 1
);

DELETE FROM Products
WHERE Discontinued = 1;

SELECT * FROM Products
WHERE SKU = 'SKU010';

SELECT * FROM Inventory
WHERE SKU = 'SKU010';

SELECT * FROM Categories;
SELECT * FROM Suppliers;
SELECT * FROM Warehouses;
SELECT * FROM Products;
SELECT * FROM Inventory;
