BEGIN TRAN;
-- First, lock Account 102
UPDATE Accounts
SET Balance = Balance - 200
WHERE AccountID = 102;
PRINT 'Session 2 locked Account 102';
-- Wait for 10 seconds
WAITFOR DELAY '00:00:10';
-- Now try to lock Account 101
UPDATE Accounts
SET Balance = Balance + 200
WHERE AccountID = 101;
PRINT 'Session 2 updated Account 101';
COMMIT TRAN;

--consistent lock order
BEGIN TRAN;
UPDATE Accounts
SET Balance = Balance - 200
WHERE AccountID = 101;
UPDATE Accounts
SET Balance = Balance + 200
WHERE AccountID = 102;
COMMIT TRAN;