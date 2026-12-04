-- task 4.1

SELECT * FROM [delivery].[AcademicTerms];

SELECT * FROM [delivery].[Sections];

DECLARE @Summer2027TermId INT = (
    SELECT TOP 1 Id
    FROM [delivery].[AcademicTerms]
    WHERE Name = 'Summer 2027'
    ORDER BY Id DESC
);

DECLARE @SourceTermId INT = (
    SELECT TOP 1 t.Id
    FROM [delivery].[AcademicTerms] AS t
    WHERE t.Id <> @Summer2027TermId
      AND EXISTS (
          SELECT 1
          FROM [delivery].[Sections] AS s
          WHERE s.TermId = t.Id
      )
    ORDER BY t.StartDate DESC, t.Id DESC
);

INSERT INTO [delivery].[Sections] 
(
	CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
) SELECT
    s.CourseId,
    @Summer2027TermId,
    s.SectionCode,
    s.Capacity,
    s.Location,
    SYSUTCDATETIME(),
    s.DeliveryMode,
    s.Status
FROM [delivery].[Sections]AS s
WHERE TermId = @SourceTermId