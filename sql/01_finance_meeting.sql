USE LmsTrainingLab;
-- task 1.1
SELECT 
	CurrencyCode,
	TotalAmount,
	PaidAmount,
	TotalAmount - PaidAmount AS stillAmount,
	CASE
        WHEN DueAtUtc IS NOT NULL AND DueAtUtc < SYSUTCDATETIME()
                                   AND (TotalAmount - PaidAmount) > 0
        THEN DATEDIFF(day, DueAtUtc, SYSUTCDATETIME())
        ELSE 0
    END AS DaysLate
FROM[finance].[Invoices]

-- Task 1.2
SELECT
    InvoiceNumber,
    StudentId,
    CurrencyCode,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS StillLeft,
    CASE
        WHEN DueAtUtc IS NOT NULL
             AND DueAtUtc < SYSUTCDATETIME()
             AND (TotalAmount - PaidAmount) > 0
        THEN DATEDIFF(day, DueAtUtc, SYSUTCDATETIME())
        ELSE 0
    END AS DaysLate
INTO #TempInvoices
FROM [finance].[Invoices];

SELECT
    InvoiceNumber,
    StudentId,
    CurrencyCode,
    TotalAmount,
    PaidAmount,
    StillLeft,
    DaysLate,
    CASE
        WHEN StillLeft > 0 AND (DaysLate > 60 OR StillLeft > 10000) THEN 'Urgent'
        WHEN StillLeft > 0 AND DaysLate > 30 THEN 'Medium'
        ELSE 'Low'
    END AS Priority
FROM #TempInvoices


--task 1.3
SELECT 
    InvoiceNumber,
        StudentId,
        CurrencyCode,
        TotalAmount,
        PaidAmount,
        TotalAmount - PaidAmount AS StillLeft,
        CASE
            WHEN DueAtUtc IS NOT NULL
                 AND DueAtUtc < SYSUTCDATETIME()
                 AND (TotalAmount - PaidAmount) > 0
            THEN DATEDIFF(day, DueAtUtc, SYSUTCDATETIME())
            ELSE 0
        END AS DaysLate
INTO #InvoiceCalc
FROM[finance].[Invoices]

SELECT
    InvoiceNumber,
    StudentId,
    CurrencyCode,
    TotalAmount,
    PaidAmount,
    StillLeft,
    DaysLate,
    CASE
        WHEN StillLeft > 0 AND (DaysLate > 60 OR StillLeft > 10000) THEN 'Urgent'
        WHEN StillLeft > 0 AND DaysLate > 30 THEN 'Medium'
        ELSE 'Low'
    END AS Priority
FROM #InvoiceCalc
ORDER BY
    CASE
        WHEN StillLeft > 0 AND (DaysLate > 60 OR StillLeft > 10000) THEN 1
        WHEN StillLeft > 0 AND DaysLate > 30 THEN 2
        ELSE 3
    END,
 StillLeft DESC;