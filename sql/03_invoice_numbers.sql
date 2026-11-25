-- task 3.1
CREATE SEQUENCE [finance].[InvoiceNumberSeq] AS BIGINT
START WITH 1
INCREMENT BY 1 
MINVALUE 1
NO CACHE;

SELECT CONCAT(
	'LAB-INV-',
	YEAR(SYSUTCDATETIME()),
	'-',
	RIGHT('000000' + CAST(NEXT VALUE FOR [finance].[InvoiceNumberSeq] AS VARCHAR(10)),6)
) AS NextInvoivceNumber

-- task 3.2


DECLARE @NextInvoivceNumber VARCHAR(30) = 
 CONCAT(
	'LAB-INV-',
	YEAR(SYSUTCDATETIME()),
	'-',
	RIGHT('000000' + CAST(NEXT VALUE FOR [finance].[InvoiceNumberSeq] AS VARCHAR(10)),6)
);

INSERT INTO [finance].[Invoices] (
	InvoiceNumber,
	StudentId,
	TermId,
	CurrencyCode,
	IssuedAtUtc,
	DueAtUtc,
	TotalAmount,
	PaidAmount,
	CreatedAtUtc

) VALUES(
	@NextInvoivceNumber,
	1,
	5,
	'EGP',
	SYSUTCDATETIME(),
	DATEADD(DAY,30,SYSUTCDATETIME()),
	4500.00,
	0.00,
	SYSUTCDATETIME()
);

-- task 3.3
DECLARE @RolledBackSeq BIGINT;
DECLARE @AfterRolledBackSeq BIGINT;

SELECT name, Current_Value 
FROM sys.sequences


BEGIN TRANSACTION;
	SET @RolledBackSeq = NEXT VALUE FOR [finance].[InvoiceNumberSeq];
	SELECT @RolledBackSeq AS NumberTakenInsideRollBackTx;
ROLLBACK TRANSACTION

SET @AfterRolledBackSeq = NEXT VALUE FOR [finance].[InvoiceNumberSeq];

SELECT	
	@RolledBackSeq AS NumberTakenInsideRollBackTx,
	@AfterRolledBackSeq AS NumberTakenInsideAfterRollBack,
	CASE 
		WHEN @AfterRolledBackSeq> @RolledBackSeq
		THEN 'NOT Rolled Back'
		ELSE 'Number was reused'
	END AS BehaviorResult;





