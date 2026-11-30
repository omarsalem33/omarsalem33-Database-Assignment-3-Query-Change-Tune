# SQL Execution Plan Report

> Fill in each section yourself. Lines starting with ">" are instructions. Delete them after you write your answer.

**Name:** Omar Salem
**Group:** 3

---

## 1. The Query

> Paste the query exactly as you received it.

```sql
-- paste your query here
```

> In one or two sentences, explain what the query does (the tables, JOIN, WHERE, ORDER BY / GROUP BY).

## 2. My Prediction (before running)

> Write your prediction before you run the query. It is okay if it is wrong. The important thing is to write it first.

- Operators I expect to see: I anticipated that SQL Server would perform a Clustered Index Scan on the `Invoices` table—since it would need to read and filter the rows without a suitable index—followed by a join with the `StudentProfiles` table. Then, it would sort all the resulting rows based on the `Remaining` column, and finally, select the top 15 records.

## 3. Setup

> Write anything you did before running the query (creating tables, adding data, existing indexes).

- Tables / row counts:
- Existing indexes:

## 4. How I Measured

> Write the commands you used.

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
-- your query
```

- Actual Execution Plan enabled with:

## 5. Measurements

> Copy the numbers from the Messages tab. Write only the numbers you got.
> | Table | Scan count | Logical reads | Physical reads | Page server reads | Read-ahead reads | Page server read-ahead reads | LOB logical reads | LOB physical reads | LOB page server reads | LOB read-ahead reads | LOB page server read-ahead reads |
> | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
> | **StudentProfiles** | 0 | 333 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
> | **Worktable (1)** | 0 | 0 | 0 | 0 | 164 | 0 | 0 | 0 | 0 | 0 | 0 |
> | **Invoices** | 9 | 11007 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
> | **Worktable (2)** | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

## 6. Execution Plan

> Add a screenshot of the Actual Execution Plan.

![Execution plan](screenshots/task06/image.png)

### Operators in the plan (right to left)

|  #  | Operator                     | Estimated rows | Actual rows | Cost % | Notes                                                                                                     |
| :-: | :--------------------------- | :------------: | :---------: | :----: | :-------------------------------------------------------------------------------------------------------- |
|  1  | Clustered Index Scan         |     205176     |   401623    |  64%   | Full scan on Invoices (700k read), filters DueAtUtc and PaidAmount < TotalAmount; Missing Index suggested |
|  2  | Compute Scalar               |     205176     |   401623    |   0%   | Computes Remaining (TotalAmount - PaidAmount) before sorting                                              |
|  3  | Sort                         |       15       |     111     |  35%   | Top N Sort descending by Remaining across parallel streams (warning icon visible)                         |
|  4  | Clustered Index Seek         |       16       |     111     |   0%   | Seeks StudentProfiles via PK_StudentProfiles for matched StudentIds                                       |
|  5  | Nested Loops (Inner Join)    |       15       |     111     |   0%   | Joins sorted invoice rows with StudentProfiles                                                            |
|  6  | Parallelism (Gather Streams) |       15       |     15      |   0%   | Merges parallel worker streams back into serial execution                                                 |
|  7  | Top                          |       15       |     15      |   0%   | Enforces TOP (15) after join and ordering                                                                 |
|  8  | Compute Scalar               |       15       |     15      |   0%   | Computes Urgency (CASE WHEN DueAtUtc < -60 days) on the final 15 rows                                     |
|  9  | SELECT                       |       15       |     15      |   0%   | Returns final result set to client                                                                        |

> For an important operator, point to it or press F4. Write the properties you noticed (Estimated vs Actual rows, Number of Executions, Predicate, Seek Predicate, etc.).

## Explanation

### Step-by-Step Execution (Right to Left)

1. **Clustered Index Scan (`finance.Invoices`):** SQL Server started by reading all 700,000 rows from the `PK_Invoices` clustered index across 8 parallel worker threads. While scanning, it pushed down the `WHERE` predicates (`DueAtUtc < SYSUTCDATETIME()` and `PaidAmount < TotalAmount`), filtering the dataset down to 401,623 matching rows.
2. **Compute Scalar (Before Sort):** For those 401,623 rows, it calculated the `Remaining` balance (`TotalAmount - PaidAmount`) immediately because the upcoming `Sort` operator needs this derived value to order the rows.
3. **Sort (Top N Sort):** Instead of sorting all 401,623 rows in memory/TempDB, SQL Server used a parallel **Top N Sort** (`ORDER BY Remaining DESC`). Each parallel thread kept only its top 15 rows, reducing the dataset to 111 candidate rows.
4. **Clustered Index Seek (`identity.StudentProfiles`) & Nested Loops (Inner Join):** For each of those 111 invoice rows, SQL Server used a **Nested Loops** join to perform a **Clustered Index Seek** on `PK_StudentProfiles` using `StudentId`, retrieving the matching `StudentNumber` directly without scanning the students table.
5. **Parallelism (Gather Streams):** All parallel worker streams were merged back into a single serial stream, preserving the sort order of `Remaining DESC`.
6. **Top (15):** SQL Server applied the final `TOP (15)` limit to the merged stream, outputting only the top 15 overdue invoices.
7. **Compute Scalar (After Top):** Finally, it evaluated the `CASE` expression for `Urgency` (`DueAtUtc < -60 days`). SQL Server deferred this calculation until after `TOP (15)` so it only had to compute it 15 times instead of 401,623 times, before passing the final rows to **SELECT**.

### Key Questions

- **Which operator is the most expensive, and why?**
  The **Clustered Index Scan** on `finance.Invoices` is the most expensive operator, accounting for **64%** of the total estimated query cost (followed by the **Sort** at **35%**). It had to read all 700,000 rows (11,007 logical reads) to find the overdue invoices because there is no supporting index on the filter columns.
- **Was it a Scan or a Seek, and why?**
  It used **both**:
  - A **Clustered Index Scan** on `finance.Invoices` because neither `DueAtUtc` nor `PaidAmount` is indexed, forcing SQL Server to inspect every page of the table.
  - A **Clustered Index Seek** on `identity.StudentProfiles` because the join condition (`sp.Id = i.StudentId`) matches the primary key (`PK_StudentProfiles`), allowing direct key lookups for the 111 rows.
- **Which join type was used, and why?**
  A **Nested Loops (Inner Join)** was used. Because the **Top N Sort** reduced the outer input (`Invoices`) down to just 111 rows before joining, and the inner input (`StudentProfiles`) has a clustered index on `Id`, doing 111 fast index seeks is much cheaper than hashing or merge-joining the entire `StudentProfiles` table.
- **Were there any warnings (missing index, implicit conversion, spill)?**
  - **Missing Index Warning:** Yes. The execution plan flagged a missing nonclustered index on `finance.Invoices (DueAtUtc)` including `(InvoiceNumber, StudentId, TotalAmount, PaidAmount)` with an estimated impact of **52.83%**.
  - **Sort Operator Warning:** Yes, a warning icon appeared on the `Sort` operator (typically indicating an excessive memory grant or a minor sort/parallelism warning), though `STATISTICS IO` confirmed `logical reads 0` on the `Worktable`, meaning no heavy disk spill occurred.
  - **Implicit Conversion:** None.

## 8. Prediction vs Actual

> Compare section 2 with section 6. What matched, what was different, and what did you learn?

- Matched:
- Different:
- What I learned:

## 9. Improvement (Optional)

To eliminate the expensive **Clustered Index Scan** (11,007 logical reads) on `finance.Invoices`, we can create the covering nonclustered index suggested by the execution plan so SQL Server can perform an **Index Seek** on `DueAtUtc` and evaluate `PaidAmount < TotalAmount` without touching the base table:

```sql
CREATE NONCLUSTERED INDEX IX_Invoices_DueAtUtc_Covering
ON finance.Invoices (DueAtUtc)
INCLUDE (InvoiceNumber, StudentId, TotalAmount, PaidAmount);
```
