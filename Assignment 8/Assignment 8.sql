CREATE DATABASE BankDB;
USE BankDB;
CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY,
    AccountHolder VARCHAR(50),
    Balance DECIMAL(12,2),
    AccountStatus VARCHAR(20)
);
INSERT INTO Accounts VALUES
(101, 'Arun', 10000, 'Active'),
(102, 'Bala', 5000, 'Active'),
(103, 'Charan', 8000, 'Inactive'),
(104, 'David', 12000, 'Active');

SELECT * FROM Accounts;

-- Qn 1
BEGIN TRY
    BEGIN TRAN;
    -- Check sender account
    IF NOT EXISTS (
        SELECT 1 FROM Accounts
        WHERE AccountID = 101
        AND AccountStatus = 'Active')
        THROW 50001, 'Sender account is invalid or inactive', 1;
    -- Check receiver account
    IF NOT EXISTS (
        SELECT 1 FROM Accounts
        WHERE AccountID = 102
        AND AccountStatus = 'Active')
        THROW 50002, 'Receiver account is invalid or inactive', 1;
    -- Check balance
    IF (SELECT Balance FROM Accounts
        WHERE AccountID = 101) < 2000
        THROW 50003, 'Insufficient balance', 1;
    -- Debit
    UPDATE Accounts
    SET Balance = Balance - 2000
    WHERE AccountID = 101;
    -- Credit
    UPDATE Accounts
    SET Balance = Balance + 2000
    WHERE AccountID = 102;
    COMMIT TRAN;
    print @@Trancount
    PRINT 'Transfer successful';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;
    THROW;
END CATCH;

--Qn 2
BEGIN TRY
    BEGIN TRAN;
    -- Debit 1000 from account 101
    UPDATE Accounts
    SET Balance = Balance - 1000
    WHERE AccountID = 101;
    -- Force an error
    THROW 50004, 'Credit operation failed', 1;
    -- This statement will not execute
    UPDATE Accounts
    SET Balance = Balance + 1000
    WHERE AccountID = 102;
    COMMIT TRAN;
END TRY
BEGIN CATCH
    SELECT XACT_STATE() AS TransactionState;
    IF XACT_STATE() <> 0
        ROLLBACK TRAN;
    PRINT 'Transaction rolled back';
    THROW;
END CATCH;

--Qn 3
CREATE TABLE TransactionFees (
    FeeID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT,
    FeeAmount DECIMAL(10,2)
);
BEGIN TRY
    BEGIN TRAN;
    -- Transfer money
    UPDATE Accounts
    SET Balance = Balance - 1000
    WHERE AccountID = 101;
    UPDATE Accounts
    SET Balance = Balance + 1000
    WHERE AccountID = 102;
    -- Create savepoint
    SAVE TRANSACTION FeeSave;
    BEGIN TRY
        -- Insert transaction fee
        INSERT INTO TransactionFees
        VALUES (101, 50);
        -- Force fee failure
        THROW 50005, 'Fee posting failed', 1;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION FeeSave;
        PRINT 'Only fee posting rolled back';
    END CATCH;
    COMMIT TRAN;
    PRINT 'Money transfer successful';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRAN;
    THROW;
END CATCH;

--Qn 4
BEGIN TRAN;
-- First, lock Account 101
UPDATE Accounts
SET Balance = Balance - 100
WHERE AccountID = 101;
PRINT 'Session 1 locked Account 101';
-- Wait for 10 seconds
WAITFOR DELAY '00:00:10';
-- Now try to lock Account 102
UPDATE Accounts
SET Balance = Balance + 100
WHERE AccountID = 102;
PRINT 'Session 1 updated Account 102';
COMMIT TRAN;

-- consistent lock order
BEGIN TRAN;
UPDATE Accounts
SET Balance = Balance - 100
WHERE AccountID = 101;
UPDATE Accounts
SET Balance = Balance + 100
WHERE AccountID = 102;
COMMIT TRAN;

--Qn 5

CREATE TABLE BankTransactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT,
    TransactionDate DATETIME,
    Amount DECIMAL(10,2),
    TransactionType VARCHAR(20)
);
INSERT INTO BankTransactions
(AccountID, TransactionDate, Amount, TransactionType)
VALUES
(101, '2026-11-01', 1000, 'Credit'),
(101, '2026-11-05', 500, 'Debit'),
(101, '2026-11-10', 2000, 'Credit'),
(102, '2026-11-12', 1500, 'Debit'),
(101, '2026-11-15', 700, 'Debit');
SELECT * FROM BankTransactions;

SELECT TransactionDate, Amount, TransactionType
FROM BankTransactions
WHERE AccountID = 101
AND TransactionDate >= '2026-11-01'
AND TransactionDate < '2026-12-01';

CREATE NONCLUSTERED INDEX IX_BankTransactions_Account_Date
ON BankTransactions
(AccountID, TransactionDate)
INCLUDE (Amount, TransactionType);