
-- My expectations before execution:
-- I anticipated that SQL Server would perform a Clustered Index Scan on the `Invoices`
-- table—since it would need to read and filter the rows without a suitable index—followed by a join with the `StudentProfiles` table.
-- Then, it would sort all the resulting rows based on the `Remaining` column, and finally, select the top 15 records.

SET STATISTICS IO, TIME ON;

SELECT TOP (15)
    i.InvoiceNumber,
    sp.StudentNumber,
    i.TotalAmount - i.PaidAmount AS Remaining,
    CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].[StudentProfiles] AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
  AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC;

SET STATISTICS IO, TIME OFF;





-- Where was my prediction wrong?
-- Step Ordering and Joins: I expected the join to occur before the sort; however,
--the actual execution involved sorting the invoices (using a Sort/Top N Sort operation) prior to the join. 
-- Subsequently, it employed a Nested Loops join with a Clustered Index Seek on the students table—targeting only a small subset of rows (88 rows)—rather than scanning the entire students table or performing a Hash Join.
-- Parallelism: Given the volume of invoice data and the high cost of read operations, I did not anticipate that the workload would be distributed across multiple threads (parallelism).
--Column Computation (Compute Scalar): I expected the calculations to be performed in a single step; instead, the process was split.
--The `Remaining` value was calculated before the sort—as it was required for the sorting logic—while the calculation for `Urgency` was deferred until after the `Top (15)` operation, ensuring it was computed for only those 15 rows.

