
-- =====================================================
-- DAY 8 - SET 3: RETAIL INVENTORY MANAGEMENT
-- MICROSOFT SQL SERVER 2025 (SSMS)
-- =====================================================

-- 1. CREATE DATABASE
IF DB_ID('RetailInventoryDay8_Set3_J8') IS NULL
BEGIN
    CREATE DATABASE RetailInventoryDay8_Set3_J8;
END;
GO

USE RetailInventoryDay8_Set3_J8;
GO

-- 2. DROP EXISTING PROCEDURE AND TABLES
DROP PROCEDURE IF EXISTS dbo.reserve_retail_stock;
GO

DROP TABLE IF EXISTS dbo.order_lines;
DROP TABLE IF EXISTS dbo.orders;
DROP TABLE IF EXISTS dbo.sales;
DROP TABLE IF EXISTS dbo.products;
GO

-- 3. CREATE PRODUCTS TABLE
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    stock INT NOT NULL
);
GO

-- 4. CREATE ORDERS TABLE
CREATE TABLE orders (
    order_id INT IDENTITY(1,1) PRIMARY KEY,
    customer_name VARCHAR(100),
    order_date DATE
);
GO

-- 5. CREATE ORDER_LINES TABLE
CREATE TABLE order_lines (
    line_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);
GO

-- 6. CREATE SALES TABLE
CREATE TABLE sales (
    sales_id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT,
    sale_month DATE,
    quantity INT,
    revenue DECIMAL(10,2),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);
GO

-- 7. INSERT PRODUCT RECORDS
INSERT INTO products
(product_id, product_name, category, stock)
VALUES
(1, 'Laptop', 'Electronics', 20),
(2, 'Mobile', 'Electronics', 15),
(3, 'Headphones', 'Electronics', 8),
(4, 'Rice Bag', 'Grocery', 100),
(5, 'Cooking Oil', 'Grocery', 40),
(6, 'Sugar', 'Grocery', 20);
GO

-- 8. CREATE STORED PROCEDURE
CREATE OR ALTER PROCEDURE dbo.reserve_retail_stock
    @p_customer_name VARCHAR(100),
    @p_product_id INT,
    @p_quantity INT,
    @p_unit_price DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @v_stock INT;
    DECLARE @v_order_id INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validate quantity
        IF @p_quantity <= 0
        BEGIN
            THROW 50001, 'Quantity must be greater than zero', 1;
        END;

        -- Validate customer name
        IF @p_customer_name IS NULL
           OR LTRIM(RTRIM(@p_customer_name)) = ''
        BEGIN
            THROW 50002, 'Customer name is required', 1;
        END;

        -- Validate unit price
        IF @p_unit_price <= 0
        BEGIN
            THROW 50003, 'Unit price must be greater than zero', 1;
        END;

        -- Check product stock and lock the row
        SELECT @v_stock = stock
        FROM products WITH (UPDLOCK, HOLDLOCK)
        WHERE product_id = @p_product_id;

        -- Check product existence
        IF @v_stock IS NULL
        BEGIN
            THROW 50004, 'Product not found', 1;
        END;

        -- Check sufficient stock
        IF @v_stock < @p_quantity
        BEGIN
            THROW 50005, 'Insufficient stock', 1;
        END;

        -- Insert order
        INSERT INTO orders
        (customer_name, order_date)
        VALUES
        (@p_customer_name, CAST(GETDATE() AS DATE));

        SET @v_order_id = SCOPE_IDENTITY();

        -- Reduce product stock
        UPDATE products
        SET stock = stock - @p_quantity
        WHERE product_id = @p_product_id
          AND stock >= @p_quantity;

        IF @@ROWCOUNT <> 1
        BEGIN
            THROW 50006, 'Stock reservation failed', 1;
        END;

        -- Insert order line
        INSERT INTO order_lines
        (order_id, product_id, quantity, unit_price)
        VALUES
        (@v_order_id, @p_product_id, @p_quantity, @p_unit_price);

        COMMIT TRANSACTION;

        -- Display successful order details
        SELECT
            'ORDER SUCCESSFUL' AS result,
            @v_order_id AS order_id,
            @p_product_id AS product_id,
            @p_quantity AS reserved_quantity;

    END TRY

    BEGIN CATCH
        IF XACT_STATE() <> 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        -- Return rollback information for this failed booking
        IF ERROR_NUMBER() BETWEEN 50001 AND 50006
        BEGIN
            SELECT
                'ROLLBACK SUCCESSFUL - STOCK AND ORDER DATA UNCHANGED'
                AS result,
                ERROR_MESSAGE() AS error_message;
        END
        ELSE
        BEGIN
            THROW;
        END;
    END CATCH;
END;
GO

-- 9. SUCCESSFUL STOCK RESERVATION
EXEC dbo.reserve_retail_stock
    @p_customer_name = 'Arun',
    @p_product_id = 1,
    @p_quantity = 2,
    @p_unit_price = 50000.00;
GO

-- 10. FAILED STOCK RESERVATION
EXEC dbo.reserve_retail_stock
    @p_customer_name = 'Bala',
    @p_product_id = 3,
    @p_quantity = 100,
    @p_unit_price = 1500.00;
GO

-- 11. DISPLAY PRODUCT STOCK
SELECT *
FROM products
ORDER BY product_id;
GO

-- 12. DISPLAY ORDERS
SELECT *
FROM orders;
GO

-- 13. DISPLAY ORDER LINES
SELECT *
FROM order_lines;
GO

-- 14. PRODUCTS WITH STOCK BELOW THEIR CATEGORY AVERAGE
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.stock,
    category_average.average_stock
FROM products p
JOIN (
    SELECT
        category,
        AVG(CAST(stock AS DECIMAL(10,2))) AS average_stock
    FROM products
    GROUP BY category
) category_average
    ON p.category = category_average.category
WHERE p.stock < (
    SELECT AVG(CAST(p2.stock AS DECIMAL(10,2)))
    FROM products p2
    WHERE p2.category = p.category
)
ORDER BY p.category, p.stock;
GO

-- 15. INSERT MONTHLY SALES RECORDS
INSERT INTO sales
(product_id, sale_month, quantity, revenue)
VALUES
(1, '2026-01-01', 10, 500000.00),
(1, '2026-02-01', 12, 600000.00),
(1, '2026-03-01', 15, 750000.00),
(1, '2026-04-01', 8, 400000.00),

(2, '2026-01-01', 20, 300000.00),
(2, '2026-02-01', 25, 375000.00),
(2, '2026-03-01', 18, 270000.00),
(2, '2026-04-01', 30, 450000.00),

(3, '2026-01-01', 15, 45000.00),
(3, '2026-02-01', 20, 60000.00),
(3, '2026-03-01', 25, 75000.00),
(3, '2026-04-01', 10, 30000.00),

(4, '2026-01-01', 50, 25000.00),
(4, '2026-02-01', 60, 30000.00),
(4, '2026-03-01', 70, 35000.00),
(4, '2026-04-01', 80, 40000.00),

(5, '2026-01-01', 40, 80000.00),
(5, '2026-02-01', 35, 70000.00),
(5, '2026-03-01', 50, 100000.00),
(5, '2026-04-01', 45, 90000.00),

(6, '2026-01-01', 30, 30000.00),
(6, '2026-02-01', 25, 25000.00),
(6, '2026-03-01', 40, 40000.00),
(6, '2026-04-01', 35, 35000.00);
GO

-- 16. TOP 3 SELLING PRODUCTS IN EACH CATEGORY
WITH ProductSales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(s.revenue) AS total_sales
    FROM products p
    JOIN sales s
        ON p.product_id = s.product_id
    GROUP BY
        p.product_id,
        p.product_name,
        p.category
),
RankedProducts AS (
    SELECT
        product_id,
        product_name,
        category,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY total_sales DESC
        ) AS sales_rank
    FROM ProductSales
)
SELECT
    product_id,
    product_name,
    category,
    total_sales,
    sales_rank
FROM RankedProducts
WHERE sales_rank <= 3
ORDER BY category, sales_rank;
GO

-- 17. MONTHLY SALES USING LAG AND LEAD
WITH MonthlySales AS (
    SELECT
        product_id,
        sale_month,
        SUM(revenue) AS monthly_revenue
    FROM sales
    GROUP BY
        product_id,
        sale_month
)
SELECT
    p.product_name,
    ms.sale_month,
    ms.monthly_revenue,

    LAG(ms.monthly_revenue) OVER (
        PARTITION BY ms.product_id
        ORDER BY ms.sale_month
    ) AS previous_month_sales,

    LEAD(ms.monthly_revenue) OVER (
        PARTITION BY ms.product_id
        ORDER BY ms.sale_month
    ) AS next_month_sales,

    ms.monthly_revenue -
    LAG(ms.monthly_revenue) OVER (
        PARTITION BY ms.product_id
        ORDER BY ms.sale_month
    ) AS month_on_month_change

FROM MonthlySales ms
JOIN products p
    ON ms.product_id = p.product_id
ORDER BY p.product_name, ms.sale_month;
GO
