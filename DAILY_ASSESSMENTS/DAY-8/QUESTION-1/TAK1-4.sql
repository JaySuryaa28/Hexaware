
IF DB_ID('BankTransferDay8DB_J8') IS NULL
BEGIN
    CREATE DATABASE BankTransferDay8DB_J8;
END;
GO

USE BankTransferDay8DB_J8;
GO

DROP PROCEDURE IF EXISTS dbo.bank_transfer;
DROP PROCEDURE IF EXISTS dbo.rollback_demo;
GO

DROP TABLE IF EXISTS dbo.transfer_fees;
DROP TABLE IF EXISTS dbo.account_transactions;
DROP TABLE IF EXISTS dbo.accounts;
GO

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    holder_name VARCHAR(100),
    balance DECIMAL(12,2),
    account_status VARCHAR(20)
);

CREATE TABLE account_transactions (
    transaction_id INT IDENTITY(1,1) PRIMARY KEY,
    account_id INT,
    transaction_type VARCHAR(30),
    amount DECIMAL(12,2),
    balance_after DECIMAL(12,2),
    transaction_time DATETIME2(6),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE transfer_fees (
    fee_id INT IDENTITY(1,1) PRIMARY KEY,
    account_id INT,
    fee_amount DECIMAL(10,2),
    fee_date DATETIME2(6),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

INSERT INTO accounts VALUES
(101, 'Arun', 10000.00, 'ACTIVE'),
(102, 'Bala', 5000.00, 'ACTIVE'),
(103, 'Kumar', 8000.00, 'ACTIVE');

INSERT INTO account_transactions
(account_id, transaction_type, amount, balance_after, transaction_time)
VALUES
(101, 'OPENING', 10000, 10000, '2026-12-01 09:00:00'),
(102, 'OPENING', 5000, 5000, '2026-12-01 09:00:00'),
(103, 'OPENING', 8000, 8000, '2026-12-01 09:00:00');
GO

-- PROCEDURE 1: BANK TRANSFER

CREATE OR ALTER PROCEDURE dbo.bank_transfer
    @p_from INT,
    @p_to INT,
    @p_amount DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @v_from_balance DECIMAL(12,2);
    DECLARE @v_from_status VARCHAR(20);
    DECLARE @v_to_status VARCHAR(20);
    DECLARE @v_count INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @p_from = @p_to OR @p_amount <= 0
        BEGIN
            THROW 50001, 'Invalid transfer details', 1;
        END;

        SELECT @v_count = COUNT(*)
        FROM accounts
        WHERE account_id = @p_from;

        IF @v_count = 0
        BEGIN
            THROW 50002, 'Source account not found', 1;
        END;

        SELECT @v_count = COUNT(*)
        FROM accounts
        WHERE account_id = @p_to;

        IF @v_count = 0
        BEGIN
            THROW 50003, 'Destination account not found', 1;
        END;

        SELECT
            @v_from_balance = balance,
            @v_from_status = account_status
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @p_from;

        SELECT
            @v_to_status = account_status
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @p_to;

        IF @v_from_status <> 'ACTIVE' OR @v_to_status <> 'ACTIVE'
        BEGIN
            THROW 50004, 'Account is not active', 1;
        END;

        IF @v_from_balance < @p_amount
        BEGIN
            THROW 50005, 'Insufficient balance', 1;
        END;

        UPDATE accounts
        SET balance = balance - @p_amount
        WHERE account_id = @p_from;

        UPDATE accounts
        SET balance = balance + @p_amount
        WHERE account_id = @p_to;

        INSERT INTO account_transactions
        (account_id, transaction_type, amount, balance_after, transaction_time)
        SELECT
            account_id,
            'TRANSFER_OUT',
            @p_amount,
            balance,
            SYSDATETIME()
        FROM accounts
        WHERE account_id = @p_from;

        INSERT INTO account_transactions
        (account_id, transaction_type, amount, balance_after, transaction_time)
        SELECT
            account_id,
            'TRANSFER_IN',
            @p_amount,
            balance,
            SYSDATETIME()
        FROM accounts
        WHERE account_id = @p_to;

        COMMIT TRANSACTION;

        PRINT 'Bank transfer completed successfully';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- PROCEDURE 2: ROLLBACK DEMONSTRATION

CREATE OR ALTER PROCEDURE dbo.rollback_demo
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @v_before DECIMAL(12,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @v_before = balance
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = 101;

        UPDATE accounts
        SET balance = balance - 500
        WHERE account_id = 101;

        THROW 50010, 'Deliberate failure after debit', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            @v_before AS balance_before,
            (SELECT balance FROM accounts WHERE account_id = 101)
                AS balance_after,
            'ROLLBACK SUCCESSFUL' AS result;
    END CATCH;
END;
GO

-- EXECUTE BANK TRANSFER

EXEC dbo.bank_transfer
    @p_from = 101,
    @p_to = 102,
    @p_amount = 1000;

SELECT *
FROM accounts
ORDER BY account_id;


-- EXECUTE ROLLBACK DEMONSTRATION

EXEC dbo.rollback_demo;

SELECT *
FROM accounts
ORDER BY account_id;


-- TRANSACTION WITH SAVEPOINT

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @source_balance DECIMAL(12,2);
    DECLARE @destination_balance DECIMAL(12,2);

    SELECT @source_balance = balance
    FROM accounts WITH (UPDLOCK, HOLDLOCK)
    WHERE account_id = 101;

    SELECT @destination_balance = balance
    FROM accounts WITH (UPDLOCK, HOLDLOCK)
    WHERE account_id = 102;

    UPDATE accounts
    SET balance = balance - 200
    WHERE account_id = 101;

    UPDATE accounts
    SET balance = balance + 200
    WHERE account_id = 102;

    INSERT INTO account_transactions
    (account_id, transaction_type, amount, balance_after, transaction_time)
    SELECT
        account_id,
        'TRANSFER_OUT',
        200,
        balance,
        SYSDATETIME()
    FROM accounts
    WHERE account_id = 101;

    INSERT INTO account_transactions
    (account_id, transaction_type, amount, balance_after, transaction_time)
    SELECT
        account_id,
        'TRANSFER_IN',
        200,
        balance,
        SYSDATETIME()
    FROM accounts
    WHERE account_id = 102;

    SAVE TRANSACTION fee_posting;

    INSERT INTO transfer_fees
    (account_id, fee_amount, fee_date)
    VALUES
    (101, 25.00, SYSDATETIME());

    ROLLBACK TRANSACTION fee_posting;

    COMMIT TRANSACTION;

    PRINT 'Transaction completed. Fee insertion rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

-- VERIFY ACCOUNT BALANCES

SELECT *
FROM accounts
ORDER BY account_id;


-- VERIFY TRANSFER FEES

SELECT *
FROM transfer_fees;


-- VERIFY TRANSACTION HISTORY

SELECT *
FROM account_transactions
ORDER BY transaction_id;


-- MONTHLY BANK STATEMENT USING WINDOW FUNCTIONS

WITH monthly_statement AS (
    SELECT
        transaction_id,
        account_id,
        transaction_type,
        amount,
        balance_after,
        transaction_time
    FROM account_transactions
    WHERE transaction_time >= '2026-12-01'
      AND transaction_time < '2027-01-01'
)
SELECT
    account_id,
    ROW_NUMBER() OVER (
        PARTITION BY account_id
        ORDER BY transaction_time, transaction_id
    ) AS row_num,
    transaction_type,
    amount,
    balance_after,
    LAG(balance_after) OVER (
        PARTITION BY account_id
        ORDER BY transaction_time, transaction_id
    ) AS previous_balance
FROM monthly_statement
ORDER BY account_id, row_num;
