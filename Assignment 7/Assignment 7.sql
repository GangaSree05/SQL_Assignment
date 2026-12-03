--create database
CREATE DATABASE LogisticsDB
--use database
USE LogisticsDB
--1.table hub
CREATE TABLE Hubs (
    HubID INT PRIMARY KEY,
    HubName VARCHAR(50),
    Region VARCHAR(50));
--2.table carriers
CREATE TABLE Carriers (
    CarrierID INT PRIMARY KEY,
    CarrierName VARCHAR(50));
--3.customers
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50));
--4.Employees table
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(50),
    ManagerID INT);
--5.Shipments table
CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    CustomerID INT,
    CarrierID INT,
    HubID INT,
    ShipmentDate DATE,
    DeliveryDate DATE, 
    ExpectedDeliveryDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (CarrierID) REFERENCES Carriers(CarrierID),
    FOREIGN KEY (HubID) REFERENCES Hubs(HubID));
--6.DeliveryEvents
CREATE TABLE DeliveryEvents (
    EventID INT PRIMARY KEY,
    ShipmentID INT,
    EventDate DATE,
    Status VARCHAR(50),
    FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID));
--7.Hubroutes
CREATE TABLE HubRoutes (
    RouteID INT PRIMARY KEY,
    FromHubID INT,
    ToHubID INT,
    FOREIGN KEY (FromHubID) REFERENCES Hubs(HubID),
    FOREIGN KEY (ToHubID) REFERENCES Hubs(HubID));

--inserting values
--hubs
INSERT INTO Hubs VALUES
(1, 'Central Depot', 'South'),
(2, 'Coimbatore Hub', 'South'),
(3, 'Chennai Hub', 'South'),
(4, 'Bangalore Hub', 'West'),
(5, 'Delhi Hub', 'North');

--carriers
INSERT INTO Carriers VALUES
(1, 'BlueDart'),
(2, 'DTDC'),
(3, 'Delhivery'),
(4, 'DHL');

--customers
INSERT INTO Customers VALUES
(1, 'Arun'),
(2, 'Priya'),
(3, 'Kumar'),
(4, 'Divya');

--Employees
INSERT INTO Employees VALUES
(1, 'Ravi', NULL),
(2, 'Suresh', 1),
(3, 'Anu', 1),
(4, 'Karthik', 2);

--Shipments
INSERT INTO Shipments VALUES
(101, 1, 1, 2, '2026-11-01', '2026-11-06','2026-11-03'),
(102, 2, 2, 3, '2026-11-02', '2026-11-04','2026-11-04'),
(103, 3, 1, 2, '2026-11-03', '2026-11-08','2026-11-05'),
(104, 4, 3, 4, '2026-11-04', '2026-11-05','2026-11-05'),
(105, 1, 2, 3, '2026-11-05', '2026-11-10','2026-11-07'),
(106, 2, 3, 4, '2026-11-06', '2026-11-07','2026-11-08');

--DeliveryEvents
INSERT INTO DeliveryEvents VALUES
(1, 101, '2026-11-03', 'In Transit'),
(2, 101, '2026-11-06', 'Delivered'),
(3, 102, '2026-11-04', 'Delivered'),
(4, 103, '2026-11-08', 'Delivered'),
(5, 104, '2026-11-05', 'Delivered'),
(6, 105, '2026-11-10', 'Delivered');

--HubRoutes
INSERT INTO HubRoutes VALUES
(1, 1, 2),
(2, 1, 3),
(3, 2, 4),
(4, 3, 5);
 
select * from Hubs;
select * from Carriers;
select * from Customers;
select * from Employees;
select * from Shipments;
select * from DeliveryEvents;
select * from HubRoutes;
--qn 1
--Find carriers that have delayed shipments 
SELECT CarrierName
FROM Carriers c
WHERE EXISTS
(
    SELECT 1
    FROM Shipments s
    WHERE s.CarrierID = c.CarrierID
);

--Display shipments with customer and carrier names
SELECT
s.ShipmentID,
c.CustomerName,
cr.CarrierName
FROM Shipments s
INNER JOIN Customers c
ON s.CustomerID = c.CustomerID
INNER JOIN Carriers cr
ON s.CarrierID = cr.CarrierID;

--Display all hubs and their shipments
SELECT
h.HubName,
s.ShipmentID
FROM Hubs h
LEFT JOIN Shipments s
ON h.HubID = s.HubID;

--shipments delayed by more than two days with carrier names
SELECT
s.ShipmentID,
cr.CarrierName,
s.ExpectedDeliveryDate,
s.DeliveryDate
FROM Shipments s
INNER JOIN Carriers cr
ON s.CarrierID = cr.CarrierID
WHERE DATEDIFF(DAY, s.ExpectedDeliveryDate, s.DeliveryDate) > 2;

--Display all carriers and their shipments
SELECT
c.CarrierName,
s.ShipmentID
FROM Carriers c
LEFT JOIN Shipments s
ON c.CarrierID = s.CarrierID;

--qn 2.Find carriers that have delayed shipments (EXISTS)

SELECT
c.CarrierID,
c.CarrierName
FROM Carriers c
WHERE EXISTS
(SELECT 1
FROM Shipments s
WHERE s.CarrierID = c.CarrierID
GROUP BY s.CarrierID
HAVING AVG(
CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate,s.DeliveryDate) AS DECIMAL(10,2))) >(
SELECT AVG(
CAST(DATEDIFF(DAY, ExpectedDeliveryDate,DeliveryDate) AS DECIMAL(10,2))
)FROM Shipments));

--using (ANY)
SELECT
    c.CarrierID,
    c.CarrierName
FROM Carriers c
WHERE
(SELECT AVG(
CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate,
s.DeliveryDate) AS DECIMAL(10,2)))
FROM Shipments s
WHERE s.CarrierID = c.CarrierID)> ANY(
SELECT AVG(
CAST(DATEDIFF(DAY, ExpectedDeliveryDate,
DeliveryDate) AS DECIMAL(10,2))
)FROM Shipments
);

-- using all
SELECT
c.CarrierID,
c.CarrierName
FROM Carriers c
WHERE
(SELECT AVG(
CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate,s.DeliveryDate) AS DECIMAL(10,2)))
FROM Shipments s
WHERE s.CarrierID = c.CarrierID)> ANY(SELECT AVG(
CAST(DATEDIFF(DAY, ExpectedDeliveryDate,
DeliveryDate) AS DECIMAL(10,2)))
FROM Shipments
);

--UNION, INTERSECT and EXCEPT

--union
SELECT HubID
FROM Shipments
WHERE ShipmentDate >= '2026-10-01'
  AND ShipmentDate < '2026-11-01'
UNION
SELECT HubID
FROM Shipments
WHERE ShipmentDate >= '2026-11-01'
  AND ShipmentDate < '2026-12-01';

--intersect
SELECT HubID
FROM Shipments
WHERE ShipmentDate >= '2026-10-01'
  AND ShipmentDate < '2026-11-01'
INTERSECT
SELECT HubID
FROM Shipments
WHERE ShipmentDate >= '2026-11-01'
  AND ShipmentDate < '2026-12-01';

--except
SELECT HubID
FROM Shipments
WHERE ShipmentDate >= '2026-10-01'
  AND ShipmentDate < '2026-11-01'
EXCEPT
SELECT HubID
FROM Shipments
WHERE ShipmentDate >= '2026-11-01'
  AND ShipmentDate < '2026-12-01';

-- qn 4. Create a ranked performance report of carriers per region using RANK, DENSE_RANK and NTILE.
SELECT c.CarrierName, AVG(CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate, 
s.DeliveryDate) AS FLOAT)) AS AverageDelay,
RANK() OVER (
ORDER BY AVG(CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate,
s.DeliveryDate) AS FLOAT)) DESC
) AS CarrierRank
FROM Carriers c
JOIN Shipments s
ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierName;


SELECT
c.CarrierName,
AVG(CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate,
s.DeliveryDate) AS FLOAT)) AS AverageDelay,
DENSE_RANK() OVER (
ORDER BY AVG(CAST(DATEDIFF(DAY, s.ExpectedDeliveryDate,
s.DeliveryDate) AS FLOAT)) DESC
) AS CarrierRank
FROM Carriers c
JOIN Shipments s
ON c.CarrierID = s.CarrierID
GROUP BY c.CarrierName;

SELECT
    ShipmentID,
    DeliveryDate,
    NTILE(4) OVER (
        ORDER BY DeliveryDate
    ) AS DeliveryGroup
FROM Shipments;

--qn 5
--cte

WITH RouteCTE AS
(
SELECT
HubID,
HubName,
0 AS Level
FROM Hubs
WHERE HubID = 1
UNION ALL
SELECT
h.HubID,
h.HubName,
r.Level + 1
FROM HubRoutes hr
JOIN RouteCTE r
ON hr.FromHubID = r.HubID
JOIN Hubs h
ON hr.ToHubID = h.HubID)
SELECT *
FROM RouteCTE;

























