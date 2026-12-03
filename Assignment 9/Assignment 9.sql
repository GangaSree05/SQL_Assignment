create database Retail_Order_Fulfilment
use Retail_Order_Fulfilment
--customer table
CREATE TABLE Customers(
CustomerID INT PRIMARY KEY IDENTITY(1,1),
CustomerName VARCHAR(100) NOT NULL,
Email VARCHAR(100));
--Suppliers table
CREATE TABLE Suppliers(
SupplierID INT PRIMARY KEY IDENTITY(1,1),
SupplierName VARCHAR(100),
SupplierPhone VARCHAR(15));
--products table
CREATE TABLE Products(
ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName VARCHAR(100),
    CostPrice DECIMAL(10,2),
    SellingPrice DECIMAL(10,2),
    StockQuantity INT,
    ReorderLevel INT,
    SupplierID INT,
    FOREIGN KEY (SupplierID)
    REFERENCES Suppliers(SupplierID));
--Orders table
CREATE TABLE Orders(
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT,
    OrderDate DATE DEFAULT GETDATE(),
    Status VARCHAR(30) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID)
    REFERENCES Customers(CustomerID));
--orderitems
CREATE TABLE OrderItems
(
    OrderItemID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    ProductID INT,
    Quantity INT,
    UnitPrice DECIMAL(10,2),

    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID),

    FOREIGN KEY (ProductID)
    REFERENCES Products(ProductID)
);
--FollowUps table
CREATE TABLE FollowUps(
    FollowUpID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    FollowUpDate DATE DEFAULT GETDATE(),
    Remarks VARCHAR(200),
    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID));
--inserting values
INSERT INTO Customers
(CustomerName, Email)
VALUES
('Arun', 'arun@gmail.com'),
('Priya', 'priya@gmail.com'),
('Kavin', 'kavin@gmail.com'),
('Divya', 'divya@gmail.com');

INSERT INTO FollowUps
(OrderID, FollowUpDate, Remarks)
VALUES
(1, DATEADD(DAY, -2, CAST(GETDATE() AS DATE)),
 'Customer contacted regarding delayed order'),
(2, CAST(GETDATE() AS DATE),
 'Order status checked with delivery team'),
(3, DATEADD(DAY, -1, CAST(GETDATE() AS DATE)),
 'Delivery confirmation received'),
(4, CAST(GETDATE() AS DATE),
 'Customer requested delivery update');

INSERT INTO Suppliers
(SupplierName, SupplierPhone)
VALUES
('ABC Electronics', '9876543210'),
('XYZ Traders', '9876543211');

INSERT INTO Products
(ProductName, CostPrice, SellingPrice,
 StockQuantity, ReorderLevel, SupplierID)
VALUES
('Laptop', 35000, 45000, 20, 5, 1),
('Mouse', 300, 500, 8, 10, 1),
('Keyboard', 700, 1000, 15, 5, 2),
('Monitor', 8000, 12000, 4, 5, 2),
('Headphones', 1000, 1500, 30, 10, 1);

INSERT INTO Orders
(CustomerID, OrderDate, Status)
VALUES
(1, '2026-11-15', 'Pending'),
(2, '2026-11-21', 'Shipped'),
(3, '2026-11-10', 'Pending'),
(1, '2026-11-22', 'Delivered');


INSERT INTO OrderItems
(OrderID, ProductID, Quantity, UnitPrice)
VALUES
(1, 1, 1, 45000),
(1, 2, 2, 500),
(2, 3, 1, 1000),
(3, 4, 1, 12000),
(4, 5, 2, 1500);

SELECT * FROM Customers;
SELECT * FROM Suppliers;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM OrderItems;
SELECT * FROM FollowUps;

--Question 1 – Create Views
CREATE VIEW vwOrderSummary
AS
SELECT
    o.OrderID,
    c.CustomerName,
    o.OrderDate,
    o.Status,
    p.ProductName,
    oi.Quantity,
    oi.UnitPrice,
    (oi.Quantity * oi.UnitPrice) AS ItemTotal
FROM Orders o
INNER JOIN Customers c
    ON o.CustomerID = c.CustomerID
INNER JOIN OrderItems oi
    ON o.OrderID = oi.OrderID
INNER JOIN Products p
    ON oi.ProductID = p.ProductID;
select * from vwOrderSummary

CREATE OR ALTER VIEW dbo.vw_LowStock
AS
SELECT
    ProductID,
    ProductName,
    StockQuantity,
    ReorderLevel
FROM dbo.Products
WHERE StockQuantity <= ReorderLevel
WITH CHECK OPTION;

SELECT * FROM dbo.vw_LowStock;

--qn 2
CREATE OR ALTER VIEW dbo.vw_DailySales
WITH SCHEMABINDING
AS
SELECT
o.OrderDate,
SUM(oi.Quantity * oi.UnitPrice) AS TotalSales,
COUNT_BIG(*) AS TotalOrderItems
FROM dbo.Orders AS o
INNER JOIN dbo.OrderItems AS oi
ON o.OrderID = oi.OrderID
GROUP BY o.OrderDate;


SELECT * FROM dbo.vw_DailySales;
--qn 3

CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @CustomerID INT,
    @OrderItems dbo.OrderItemType READONLY,
    @OrderNumber INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @OrderNumber = NULL;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- STEP 1: Validate customer
        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.customers
            WHERE customer_id = @CustomerID)
        BEGIN
            THROW 50001, 'Customer does not exist.', 1;
        END;
        -- STEP 2: Validate order items
        IF NOT EXISTS (SELECT 1 FROM @OrderItems)
        BEGIN
            THROW 50002, 'Order must contain at least one item.', 1;
        END;
        -- STEP 3: Validate quantity and price
        IF EXISTS
        (
            SELECT 1
            FROM @OrderItems
            WHERE quantity <= 0
               OR unit_price <= 0
        )
        BEGIN
            THROW 50003, 'Invalid quantity or unit price.', 1;
        END;
        -- STEP 4: Check whether products exist
        IF EXISTS
        (
            SELECT 1
            FROM @OrderItems i
            LEFT JOIN dbo.products p
                WITH (UPDLOCK, HOLDLOCK)
                ON i.product_id = p.product_id
            WHERE p.product_id IS NULL
        )
        BEGIN
            THROW 50004, 'Product does not exist.', 1;
        END;
        -- STEP 5: Validate available stock
        IF EXISTS
        (
            SELECT i.product_id
            FROM @OrderItems i
            INNER JOIN dbo.products p
                WITH (UPDLOCK, HOLDLOCK)
                ON i.product_id = p.product_id
            GROUP BY
                i.product_id,
                p.stock_quantity
            HAVING SUM(i.quantity) > p.stock_quantity
        )
        BEGIN
            THROW 50005, 'Insufficient stock available.', 1;
        END;
        -- STEP 6: Insert the order
        INSERT INTO dbo.orders
        (
            customer_id,
            order_date,
            status
        )
        VALUES
        (
            @CustomerID,
            CAST(GETDATE() AS DATE),
            'Pending'
        );
        -- Get the newly generated order ID
        SET @OrderNumber = SCOPE_IDENTITY();
        -- STEP 7: Insert order items
        INSERT INTO dbo.order_items
        (
            order_id,
            product_id,
            quantity,
            unit_price
        )
        SELECT
            @OrderNumber,
            product_id,
            quantity,
            unit_price
        FROM @OrderItems;
        -- STEP 8: Reduce product stock
        UPDATE p
        SET p.stock_quantity =
            p.stock_quantity - i.total_quantity
        FROM dbo.products p
        INNER JOIN
        (       SELECT
                product_id,
                SUM(quantity) AS total_quantity
            FROM @OrderItems
            GROUP BY product_id) i
        ON p.product_id = i.product_id;
        -- STEP 9: Save all changes
        COMMIT TRANSACTION;
        PRINT 'Order placed successfully.';
    END TRY
    BEGIN CATCH
        -- Reverse changes if transaction is active
        IF XACT_STATE() <> 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;
        SET @OrderNumber = NULL;
        THROW;
    END CATCH;
END;
GO
--qn 4
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax
(
@OrderID INT,
@TaxRate DECIMAL(5,2)
)
RETURNS DECIMAL(18,2)
AS
BEGIN
DECLARE @Total DECIMAL(18,2);
SELECT
@Total = ISNULL(
SUM(Quantity * UnitPrice), 0)
FROM dbo.OrderItems
WHERE OrderID = @OrderID;
RETURN @Total * (1 + @TaxRate);
END;

SELECT *
FROM dbo.fn_CustomerOrders(1);

--qn 5
DECLARE
    @OrderID INT;
-- STEP 1: Declare cursor
DECLARE OrderCursor CURSOR LOCAL FAST_FORWARD
FOR
SELECT order_id
FROM dbo.orders
WHERE status = 'Pending'
AND order_date < DATEADD(DAY, -3, CAST(GETDATE() AS DATE));
-- STEP 2: Open cursor
OPEN OrderCursor;
-- STEP 3: Fetch first row
FETCH NEXT FROM OrderCursor
INTO @OrderID;
-- STEP 4: Process each row
WHILE @@FETCH_STATUS = 0
BEGIN
    -- Create follow-up record
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.order_followups
        WHERE order_id = @OrderID
    )
    BEGIN
        INSERT INTO dbo.order_followups
        (
            order_id,
            followup_date,
            remarks
        )
        VALUES
        (
            @OrderID,
            CAST(GETDATE() AS DATE),
            'Order pending for more than 3 days'
        );
    END;
    -- Fetch next row
    FETCH NEXT FROM OrderCursor
    INTO @OrderID;
END;
-- STEP 5: Close cursor
CLOSE OrderCursor;
-- STEP 6: Deallocate cursor
DEALLOCATE OrderCursor;
GO