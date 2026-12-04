CREATE TABLE academic.PassMarkHistory
(
    HistoryId    INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CourseId     INT               NOT NULL,
    OldPassMark  DECIMAL(5,2)      NOT NULL,
    NewPassMark  DECIMAL(5,2)      NOT NULL,
    ChangedAtUtc DATETIME2(3)      NOT NULL,
    ChangedBy    NVARCHAR(128)     NOT NULL
);


DECLARE @NewPassMark DECIMAL(5,2) = 65.00;
DECLARE @ChangedAtUtc DATETIME2(3) = SYSUTCDATETIME();
DECLARE @ChangedBy NVARCHAR(128) = SUSER_SNAME();
UPDATE c
SET c.PassingScore = @NewPassMark          -- (1) عدّل الدرجة في جدول الكورسات
OUTPUT
    inserted.Id,                         -- (2) خد رقم الكورس
    deleted.PassingScore,                --     والدرجة القديمة (قبل التعديل)
    inserted.PassingScore,               --     والدرجة الجديدة (بعد التعديل)
    @ChangedAtUtc,                       --     ووقت التعديل
    @ChangedBy                           --     واسم الشخص اللي عدّل
INTO academic.PassMarkHistory            -- (3) وادخلهم فورًا في جدول التاريخ
    (CourseId, OldPassMark, NewPassMark, ChangedAtUtc, ChangedBy)
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON c.DepartmentId = d.Id
WHERE d.Code = N'DSAI'                   -- (4) بشرط يكون الكورس تبع قسم DSAI
  AND c.PassingScore <> @NewPassMark;    --     ودرجة نجاحه مش 65 أصلًا