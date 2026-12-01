SET STATISTICS IO ,TIME ON

CREATE INDEX IX_Users_Email ON [identity].Users (Email) INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName ON [identity].Users (LastName) INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber);

SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;

SELECT Id , Email
FROM [identity].Users 
WHERE 
	CreatedAtUtc >= '2026-03-01T00:00:00' 
	AND CreatedAtUtc < '2026-04-01T00:00:00'


	--7.2
--SELECT Id, InvoiceId, Amount
--FROM finance.Payments
--WHERE DATEDIFF(DAY, PaidAtUtc,
--SYSUTCDATETIME()) <= 30;


SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, SYSUTCDATETIME());


-- 7.3
SELECT Id,FirstName,LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';


-- 7.4
--SELECT *
--FROM operations.AuditLogs
--WHERE Id + 1 = 50001;

SELECT *
FROM operations.AuditLogs
WHERE Id  = 50000;


-- 7.5
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= N'LAB-INV-2026-000001';

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= 'LAB-INV-2026-000001';

--7.6

DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;

-- 7.7
DECLARE @LastName NVARCHAR(100) = N'Hassan';
DECLARE @Sql NVARCHAR(MAX) = N'SELECT Id, FirstName, Email FROM [identity].Users';

IF @LastName IS NOT NULL
BEGIN
    SET @Sql += N' WHERE LastName = @pLastName';
    EXEC sp_executesql @Sql, N'@pLastName NVARCHAR(100)', @pLastName = @LastName;
END
ELSE
BEGIN
    EXEC sp_executesql @Sql;
END

-- 7.8


--leo.alexander.005@faculty.northbridge.edu

SELECT Id,FirstName, LastName
FROM [identity].Users
WHERE TRIM(Email) = N'leo.alexander.005@faculty.northbridge.edu'

DECLARE @Email2 NVARCHAR(320) = TRIM(N'  leo.alexander.005@faculty.northbridge.edu  ');

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email2;







