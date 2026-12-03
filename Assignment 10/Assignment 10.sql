CREATE DATABASE RetailDB;
USE RetailDB;

-- TABLE CREATION

CREATE TABLE ProductPrice
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    CostPrice DECIMAL(10,2),
    SellingPrice DECIMAL(10,2)
);

CREATE TABLE PriceAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    OldPrice DECIMAL(10,2),
    NewPrice DECIMAL(10,2),
    ChangedBy VARCHAR(100),
    ChangedAt DATETIME2
);

CREATE TABLE RejectedPriceAttempts
(
    AttemptID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    OldPrice DECIMAL(10,2),
    AttemptedPrice DECIMAL(10,2),
    AttemptedBy VARCHAR(100),
    AttemptedAt DATETIME2,
    Reason VARCHAR(200)
);

-- INSERT SAMPLE VALUES

INSERT INTO ProductPrice
VALUES
(1, 'Laptop', 40000, 45000),
(2, 'Mobile', 10000, 12000),
(3, 'Headphones', 1000, 1500),
(4, 'Keyboard', 500, 800),
(5, 'Mouse', 200, 350);

SELECT * FROM ProductPrice;

-- QN1

CREATE TRIGGER trg_ProductPrice_Audit
ON ProductPrice
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO PriceAudit
    (ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt)
    SELECT
        d.ProductID,
        d.SellingPrice,
        i.SellingPrice,
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM deleted d
    INNER JOIN inserted i
        ON d.ProductID = i.ProductID
    WHERE d.SellingPrice <> i.SellingPrice;
END;
GO

-- Single-row update

UPDATE ProductPrice
SET SellingPrice = 48000
WHERE ProductID = 1;

SELECT * FROM PriceAudit;

-- Multi-row update

UPDATE ProductPrice
SET SellingPrice = SellingPrice + 100
WHERE ProductID IN (2, 3, 4);

SELECT * FROM PriceAudit;


-- QN2

CREATE TRIGGER trg_ProductPrice_Validate
ON ProductPrice
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE SellingPrice < CostPrice
    )
    BEGIN
        INSERT INTO RejectedPriceAttempts
        (ProductID, OldPrice, AttemptedPrice,
         AttemptedBy, AttemptedAt, Reason)
        SELECT
            i.ProductID,
            d.SellingPrice,
            i.SellingPrice,
            ORIGINAL_LOGIN(),
            SYSDATETIME(),
            'Selling price is below cost price'
        FROM inserted i
        INNER JOIN deleted d
            ON i.ProductID = d.ProductID
        WHERE i.SellingPrice < i.CostPrice;

        RETURN;
    END;

    UPDATE p
    SET
        p.ProductName = i.ProductName,
        p.CostPrice = i.CostPrice,
        p.SellingPrice = i.SellingPrice
    FROM ProductPrice p
    INNER JOIN inserted i
        ON p.ProductID = i.ProductID;
END;
GO

-- Test invalid update

UPDATE ProductPrice
SET SellingPrice = 9000
WHERE ProductID = 2;

SELECT * FROM RejectedPriceAttempts;

-- Test valid update

UPDATE ProductPrice
SET SellingPrice = 13000
WHERE ProductID = 2;

SELECT * FROM ProductPrice;


-- QN3

-- Single-row update

UPDATE ProductPrice
SET SellingPrice = 50000
WHERE ProductID = 1;

SELECT * FROM ProductPrice;
SELECT * FROM PriceAudit;

-- Multi-row valid update

UPDATE ProductPrice
SET SellingPrice = SellingPrice + 200
WHERE ProductID IN (3, 4, 5);

SELECT * FROM ProductPrice;

-- Multi-row invalid update

UPDATE ProductPrice
SET SellingPrice =
    CASE
        WHEN ProductID = 1 THEN 55000
        WHEN ProductID = 2 THEN 9000
        WHEN ProductID = 3 THEN 2000
    END
WHERE ProductID IN (1, 2, 3);

SELECT * FROM ProductPrice;
SELECT * FROM RejectedPriceAttempts;


-- QN4

-- 1. Hidden Logic:
-- Triggers execute automatically, so developers
-- may not know that additional operations happen.
-- This makes debugging difficult.

-- 2. Cascading Effects:
-- One trigger may activate another trigger,
-- causing unexpected operations and performance issues.

-- Application code is better for sending email
-- notifications after an order is confirmed because
-- it requires external services and error handling.


-- QN5

CREATE PROCEDURE GetProductReport
    @SortColumn SYSNAME,
    @SortDirection VARCHAR(4)
AS
BEGIN
    SET NOCOUNT ON;
    IF @SortColumn NOT IN
    ('ProductID', 'ProductName', 'CostPrice', 'SellingPrice')
    BEGIN
        THROW 50001, 'Invalid sort column', 1;
    END;
    IF UPPER(@SortDirection) NOT IN ('ASC', 'DESC')
    BEGIN
        THROW 50002, 'Invalid sort direction', 1;
    END;
    DECLARE @SQL NVARCHAR(MAX);
    SET @SQL =
        N'SELECT * FROM ProductPrice ORDER BY '
        + QUOTENAME(@SortColumn)
        + ' ' + UPPER(@SortDirection);
    EXEC sp_executesql @SQL;
END;
GO
-- Test ascending order
EXEC GetProductReport
    'SellingPrice', 'ASC';
-- Test descending order
EXEC GetProductReport
    'ProductName', 'DESC';
-- SQL injection test
EXEC GetProductReport
    'ProductID; DROP TABLE ProductPrice;--',
    'ASC';
-- Verify table still exists
SELECT * FROM ProductPrice;
-- Additional parameterized dynamic SQL
DECLARE @SQL NVARCHAR(MAX);
SET @SQL =
    N'SELECT * FROM ProductPrice WHERE ProductName = @Name';
EXEC sp_executesql
    @SQL,
    N'@Name VARCHAR(100)',
    @Name = 'Laptop';

SELECT * FROM ProductPrice;
SELECT * FROM PriceAudit;
SELECT * FROM RejectedPriceAttempts;