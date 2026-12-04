-- 5.1 - Marketing needs the course catalog: course code, title and credits, with headers a non-technical person can read.
-- Show the heaviest courses first. Courses with the same credits should be in alphabetical order.
SELECT 
	Code,
	Title,
	CreditHours
FROM [academic].[Courses]
ORDER BY 
	CreditHours DESC,
	Title ASC;

-- 5.2 - The quality office wants to call 5 random students for a satisfaction survey. They should get a different 5 every time
-- they ask.

SELECT TOP(5) *
FROM [identity].[Users] 
ORDER BY NEWID();


--5.3 - Some emails were imported with spaces at the start or the end, and those users cannot log in. Find them. Be careful:
--the obvious solution misses some of them
-- المسافات في اخر الايميل بحصل ليها ignore ??
SELECT *
FROM [identity].[Users] as u
WHERE u.Email LIKE ' %' OR ('|' + u.Email + '|') LIKE '|% |';

-- 5.4- The rule is that emails are stored in lowercase. Find every email that breaks the rule.
SELECT *
FROM [identity].[Users]
WHERE HASHBYTES('SHA2_256', Email) <> HASHBYTES('SHA2_256', LOWER(Email));


--5.5- Find the emails that are clearly invalid: no @, nothing before the @, or no dot in the part after it.
SELECT *
FROM [identity].[Users]
WHERE 
    Email NOT LIKE '%@%'
OR  Email LIKE '@%'
OR  Email LIKE '%@'
OR  Email NOT LIKE '%@_%.%'
OR  CHARINDEX('.', Email, CHARINDEX('@', Email) + 1) = 0;


--5.6 IT wants the list of email providers our users use, each one once, alphabetically.
--SELECT DISTINCT Email 
--FROM [identity].[Users]
--ORDER BY Email;

SELECT DISTINCT 
	LOWER(SUBSTRING(Email, CHARINDEX('@',Email) +1 , LEN(Email))) AS EmailProvider
FROM [identity].[Users]
WHERE CHARINDEX('@', Email) > 0
ORDER BY EmailProvider

-- 5.7 Show all users ordered by their last login, most recent first. Users who have never logged in must come at the very
-- end, not at the top.

SELECT * 
FROM [identity].[Users]
ORDER BY 
	CASE WHEN LastLoginAtUtc IS NULL 
	THEN 1 
	ELSE 0
	END ASC,
	LastLoginAtUtc DESC,CreatedAtUtc ASC;

-- 5.8 Finance wants every payment received during October 2026. Payments made late on 31 October must be included too.

SELECT * 
FROM [finance].[Payments]
WHERE PaidAtUtc >= '2026-10-01'
  AND PaidAtUtc < '2026-11-01';

-- 5.9 Fraud check: list the payments made between midnight and 5 in the morning, Cairo time. Show the payment time in Cairo time.

SELECT *,
	CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS TIME) AS PaidAtCairo
FROM [finance].[Payments]
WHERE 
	CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS TIME) >= '00:00:00'
	AND CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS TIME) <  '05:00:00';


-- 5.10 The schedule office wants every attendance session that was held on a Friday.

SELECT * 
FROM [attendance].[AttendanceSessions]
WHERE DATENAME(WEEKDAY, SessionDate) = 'Friday'; 

-- 5.11  
SELECT PhoneNumber
FROM [identity].[Users]
WHERE
PhoneNumber IS NOT NULL AND LEN(PhoneNumber) = 13 AND -- check phone number len 
	PhoneNumber LIKE '+2010%' 
OR  PhoneNumber LIKE '+2012%'
OR  PhoneNumber LIKE '+2011%'
OR  PhoneNumber LIKE '+2015%';

-- 5.12 For privacy, the call center screen must show phone numbers with only the first 3 and the last 2 digits visible. Hide the other digits with stars.

SELECT
    PhoneNumber,
    CASE
        WHEN LEN(TRIM(PhoneNumber)) <= 5 THEN PhoneNumber
        ELSE LEFT(TRIM(PhoneNumber), 5)
           + REPLICATE('*', LEN(TRIM(PhoneNumber)) - 5)
           + RIGHT(TRIM(PhoneNumber), 2)
    END AS MaskedPhoneNumber
FROM [identity].[Users]
WHERE PhoneNumber IS NOT NULL;

--5.13 Finance wants the running number at the end of each invoice number (the part after the last dash) as a real number they can sort by.

SELECT InvoiceNumber,
RIGHT(TRIM(InvoiceNumber) ,5) AS LastNumberAfterLastDash
FROM[finance].[Invoices]


-- 5.14 
SELECT *,
	CASE 
		WHEN EstimatedMinutes IS NULL THEN 'Not Set'
		ELSE 
		CONCAT(
				(NULLIF(CONCAT(EstimatedMinutes/60,' h '), '0 h ')),
				(CONCAT(EstimatedMinutes % 60, ' min'))
			  )
		END AS FormattedLength
FROM[content].[Lessons]


-- 5.15
SELECT * 
FROM[communication].[Announcements]
WHERE Title LIKE '%[0-9][%]%'
   OR Body  LIKE '%[0-9][%]%';


-- 5.16
SELECT TOP(5) WITH TIES *
FROM [finance].[Invoices]
ORDER BY TotalAmount DESC

-- 5.17
SELECT TOP(10) PERCENT *
FROM [finance].[Payments]
ORDER BY Amount DESC

-- 5.18

SELECT * 
FROM[delivery].[Sections]
WHERE Location <> 'Hell A';

-- 5.19
SELECT 
	Id,
	TotalAmount, PaidAmount, 
	(TotalAmount - PaidAmount) AS AmountOwed,
	CASE 
		WHEN PaidAmount = 0 THEN 'Not Paid'
		ELSE 'Partially Paid'
	END AS PaymentStatus, 
	CASE 
		WHEN DueAtUtc < CAST(GETDATE() AS DATE) THEN 'Overdue'
		ELSE 'Not Overdue'
	END AS OverdueStauts,
	CAST(ISNULL((PaidAmount * 100) / NULLIF(TotalAmount,0),0) AS DECIMAL(5,1)) AS PercentagePaid
FROM [finance].[Invoices]
WHERE TotalAmount - PaidAmount > 0
ORDER BY AmountOwed DESC;



-- 5.20
SELECT
    Id,
    FirstName,
    Email,
    CreatedAtUtc
FROM [identity].[Users]
ORDER BY CreatedAtUtc DESC, UserId DESC
OFFSET 40 ROWS FETCH NEXT 20 ROWS ONLY;

--5.21
SELECT TOP(50) *
FROM [operations].[AuditLogs]
WHERE Id > @LastId
ORDER BY Id ASC;


--5.22
SELECT TOP (10)
    Id,
    InvoiceId,
    amount,
    PaidAtUtc
FROM [finance].[Payments]
ORDER BY PaidAtUtc DESC, Id DESC;


--5.23

SELECT *FROM [content].[Lessons]


SELECT TOP(10)
	UPPER(TRIM(Title)) AS LessonTitle,
    LEN(TRIM(Title)) AS TitleLength,
	CASE 
		WHEN EstimatedMinutes IS NULL THEN 'Not Set' 
		WHEN EstimatedMinutes <= 15 THEN 'Quick' 
		WHEN EstimatedMinutes <= 45 THEN 'Standard'
		ELSE 'Long'
	END AS LessonCategory
FROM [content].[Lessons]
WHERE IsPublished = 1 AND LEN(TRIM(Title)) > 40
GROUP BY
    UPPER(TRIM(Title)),
    LEN(TRIM(Title)),
    CASE
        WHEN EstimatedMinutes IS NULL THEN 'Not Set'
        WHEN EstimatedMinutes <= 15 THEN 'Quick'
        WHEN EstimatedMinutes <= 45 THEN 'Standard'
        ELSE 'Long'
    END
ORDER BY TitleLength DESC


-- 5.24
SELECT TOP(12)
	CONVERT(VARCHAR(7) , DueAtUtc, 120) AS DueMonth,
	CurrencyCode,
	CASE
		WHEN  PaidAmount = 0 THEN 'Not Paid'
		ELSE 'Partially Paid'
	END AS PaymentState,
	SUM(TotalAmount - PaidAmount) AS TotalAmountOwed
FROM [finance].[Invoices]
WHERE
	DueAtUtc < CAST(GETDATE() AS DATE)
	AND PaidAmount < TotalAmount
GROUP BY
    CONVERT(VARCHAR(7), DueAtUtc, 120),
    CurrencyCode,
    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END
ORDER BY DueMonth DESC