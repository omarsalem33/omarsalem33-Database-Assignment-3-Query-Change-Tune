-- 11.1 The Academic Director raises the pass mark of every DSAI course to 65.
UPDATE academic.Courses
SET PassingScore = 65
WHERE DepartmentId IN(
    SELECT Id
    FROM academic.Departments
    WHERE Code ='DSAI'
)

SELECT TOP(20) *
FROM academic.Courses

SELECT TOP(20) *
FROM academic.Departments

--11.2
SELECT
    e.Id,
    e.SectionId,
    e.StudentId,
    e.FinalScore,
    CASE
        WHEN e.FinalScore >= 90 THEN 'A'
        WHEN e.FinalScore >= 80 THEN 'B'
        WHEN e.FinalScore >= 70 THEN 'C'
        WHEN e.FinalScore >= 60 THEN 'D'
        ELSE 'F'
    END AS LetterGrade
FROM delivery.Enrollments AS e
WHERE e.FinalScore IS NOT NULL
  AND e.CompletedAtUtc IS NOT NULL; 

-- 11.3

--DELETE ur
--FROM [identity].UserRoles AS ur
--INNER JOIN [identity].Roles AS r
--    ON ur.RoleId = r.Id
--WHERE r.Name = N'Teaching Assistant';

--DELETE FROM [identity].Roles
--WHERE Name = N'Teaching Assistant';

--SELECT * FROM [identity].Roles;


DELETE FROM [identity].UserRoles
WHERE Id IN(
    SELECT Id
    FROM [identity].Roles
    WHERE Name = N'Teaching Assistant'
)


-- 11.4



CREATE TABLE finance.StagingPayments
(
    StagingId      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    InvoiceNumber  NVARCHAR(50)      NOT NULL,
    Amount         DECIMAL(18,2)     NOT NULL,
    PaidAtUtc      DATETIME2(3)      NOT NULL,
    PaymentMethod  NVARCHAR(30)      NULL,
    ExternalRef    NVARCHAR(100)     NULL
);

INSERT INTO finance.StagingPayments (InvoiceNumber, Amount, PaidAtUtc, PaymentMethod, ExternalRef)
VALUES
    (N'INV-2026-001', 1500.00, '2026-12-01T01:10:00', N'Card',          N'TXN-10001'),
    (N'INV-2026-002', 2250.50, '2026-12-01T01:12:00', N'BankTransfer',  N'TXN-10002'),
    (N'INV-2026-003',  950.00, '2026-12-01T01:15:00', N'Card',          N'TXN-10003');

SELECT * FROM finance.StagingPayments;
TRUNCATE TABLE finance.StagingPayments;





