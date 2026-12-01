DECLARE @Pattern NVARCHAR(50) = N'%';

SELECT *
FROM operations.AuditLogs
WHERE CAST(Id AS VARCHAR(20)) LIKE @Pattern
ORDER BY OccurredAtUtc  DESC, Id DESC;


--What happened: During execution of the query on operations.AuditLogs, the Sort operator exceeded its granted memory and spilled intermediate sort data to tempdb (with a Sort warning shown in the execution plan), accounting for 86% of the query cost and 0:07:27 of operator time out of 00:13:25 total runtime.   Why it happened: SQL Server underestimated the output cardinality (1,085,220 estimated rows vs. 12,058,000 actual rows, i.e., 1111% of the estimate) due to the local variable @Pattern combined with CAST(Id AS VARCHAR(20)) LIKE @Pattern (and implicit conversion), resulting in an undersized memory grant for sorting wide rows (8638 B estimated row size from SELECT *) across parallel threads.   What the spill level means: The spill level indicates how many merge passes/levels tempdb required to complete the sort when memory was insufficient (Spill Level 1 means single-pass merge to disk; higher levels like 2+ mean multi-pass merging on tempdb because even the merge phase exceeded available memory).Why it is slow: Writing and reading temporary sort runs on tempdb disk I/O is far slower than in-memory sorting, increases tempdb contention and I/O wait time, and is amplified here by sorting 12,058,000 wide rows (SELECT *)



	SELECT *
	FROM operations.AuditLogs
	WHERE Id >= 1
	ORDER BY OccurredAtUtc DESC, Id DESC;