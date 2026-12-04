--SELECT * FROM [academic].[Departments];
--task 2,1
INSERT INTO [academic].[Departments] (Code, Name)
	VALUES('DSAI' , 'Data Science & Artificial Intelligence');


--task 2.2
--SELECT * FROM [academic].[Courses];

INSERT INTO [academic].[Courses] (
	DepartmentId,
	Code,
	Title,
	Description,
	CreditHours,
	PassingScore
)
SELECT 
	Id,
	'DSAI-101',
	'Introduction to Data Analysis',
	'Catalog course in Data Analysis with lectures, applied work, and assessed learning outcomes.',
	3,
	60
FROM[academic].[Departments]
WHERE Code = 'DSAI';

--task 2.3

SELECT * FROM[delivery].[AcademicTerms];

INSERT INTO [delivery].[AcademicTerms] (
	AcademicYear,
	TermCode,
	Name, 
	RegistrationStartDate,
	RegistrationEndDate, 
	StartDate,
	EndDate
)
VALUES(
	2027,
	'Summer',
	'Summer 2027',
	'2027-05-01',
    '2027-06-10',
    '2027-06-15',
    '2027-08-31'
);

--task2.4

SELECT * FROM[communication].[Announcements];

INSERT INTO [communication].[Announcements] (
	Title,
	Body, 
	PublishedAtUtc,
	CreatedAtUtc,
	CreatedByUserId
)
VALUES(
	'Summer 2027 Registration Opens May 1',
    'Registration for the Summer 2027 term opens on 1 May 2027.',
	SYSUTCDATETIME(),
    SYSUTCDATETIME(),
	1
);

--task 2.5

SELECT * FROM [identity].[Roles];

INSERT INTO [identity].[Roles] (
	Code,
	Name,
	Description,
	IsSystem
)VALUES(
	'ASSISTANT',
	'Teaching Assistants',
	'Assists instructors with labs, grading, and student support',
	1
);

