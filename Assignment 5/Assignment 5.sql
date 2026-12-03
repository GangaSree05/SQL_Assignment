CREATE DATABASE RetailInventoryDB
USE RetailInventoryDB

--table creation
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    SupplierPhone VARCHAR(15) UNIQUE NOT NULL
);

CREATE TABLE Warehouses (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    SKU VARCHAR(30) UNIQUE NOT NULL,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID),
    SupplierID INT FOREIGN KEY REFERENCES Suppliers(SupplierID)
);

CREATE TABLE Stock (
    StockID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    WarehouseID INT FOREIGN KEY REFERENCES Warehouses(WarehouseID),
    Quantity INT CHECK (Quantity >= 0) DEFAULT 0,
    ReorderLevel INT DEFAULT 10,
    UNIQUE(ProductID, WarehouseID)
);

CREATE TABLE PurchaseOrders (
    PurchaseOrderID INT IDENTITY(1,1) PRIMARY KEY,
    PONumber INT UNIQUE,
    SupplierID INT FOREIGN KEY REFERENCES Suppliers(SupplierID),
    OrderDate DATE DEFAULT GETDATE()
);

CREATE TABLE PurchaseOrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    PurchaseOrderID INT FOREIGN KEY REFERENCES PurchaseOrders(PurchaseOrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT CHECK (Quantity > 0)
);

CREATE TABLE SupplierFeed (
    FeedID INT IDENTITY(1,1) PRIMARY KEY,
    SKU VARCHAR(30),
    WarehouseID INT FOREIGN KEY REFERENCES Warehouses(WarehouseID),
    Quantity INT CHECK (Quantity >= 0)
);

--Use a SEQUENCE object to generate purchase-order numbers and explain when IDENTITY or SEQUENCE is the better choice.
CREATE SEQUENCE POSequence
START WITH 1001
INCREMENT BY 1;
SELECT NEXT VALUE FOR POSequence;

--Insert at least 10 rows per table and demonstrate four deliberately failing inserts (duplicate key, missing parent, negative quantity, NULL in a mandatory column).
INSERT INTO Categories VALUES
('Electronics'),('Furniture'),('Clothing'),
('Groceries'),('Books'),('Sports'),
('Footwear'),('Kitchen'),('Beauty'),('Toys');

INSERT INTO Suppliers VALUES
('ABC','9876543210'),
('Global','9876543211'),
('Prime','9876543212'),
('Tech','9876543213'),
('Smart','9876543214'),
('City','9876543215'),
('Mega','9876543216'),
('National','9876543217'),
('Reliable','9876543218'),
('Sunrise','9876543219');

INSERT INTO Warehouses VALUES
('WH1'),('WH2'),('WH3'),('WH4'),('WH5'),
('WH6'),('WH7'),('WH8'),('WH9'),('WH10');

INSERT INTO Products VALUES
('S001','Laptop',1,1),
('S002','Chair',2,2),
('S003','Shirt',3,3),
('S004','Rice',4,4),
('S005','Book',5,5),
('S006','Football',6,6),
('S007','Shoes',7,7),
('S008','Mixer',8,8),
('S009','Cream',9,9),
('S010','Toy Car',10,10);

INSERT INTO Stock (ProductID,WarehouseID,Quantity) VALUES
(1,1,50),(2,2,100),(3,3,200),(4,4,150),
(5,5,75),(6,6,60),(7,7,90),(8,8,40),
(9,9,120),(10,10,80);

INSERT INTO PurchaseOrders (PONumber,SupplierID) VALUES
(NEXT VALUE FOR POSequence,1),
(NEXT VALUE FOR POSequence,2),
(NEXT VALUE FOR POSequence,3),
(NEXT VALUE FOR POSequence,4),
(NEXT VALUE FOR POSequence,5),
(NEXT VALUE FOR POSequence,6),
(NEXT VALUE FOR POSequence,7),
(NEXT VALUE FOR POSequence,8),
(NEXT VALUE FOR POSequence,9),
(NEXT VALUE FOR POSequence,10);

INSERT INTO PurchaseOrderItems VALUES
(1,1,10),(2,2,20),(3,3,30),(4,4,15),
(5,5,25),(6,6,12),(7,7,18),(8,8,10),
(9,9,20),(10,10,15);

INSERT INTO SupplierFeed (SKU,WarehouseID,Quantity) VALUES
('S001',1,65),('S002',2,120),('S003',3,180),
('S004',4,175),('S005',5,90),('S006',6,70),
('S007',7,110),('S008',8,55),('S009',9,140),
('S010',10,95);

select * from Categories;
select * from Suppliers;
select * from Warehouses;
select * from Products
select * from Stock;
select * from PurchaseOrders;
select * from PurchaseOrderItems;
select * from SupplierFeed;

MERGE Stock AS T
USING (
    SELECT P.ProductID,F.WarehouseID,F.Quantity
    FROM SupplierFeed F
    JOIN Products P ON F.SKU=P.SKU
) AS S
ON T.ProductID=S.ProductID
AND T.WarehouseID=S.WarehouseID
WHEN MATCHED THEN
UPDATE SET T.Quantity=S.Quantity
WHEN NOT MATCHED THEN
INSERT (ProductID,WarehouseID,Quantity)
VALUES (S.ProductID,S.WarehouseID,S.Quantity);