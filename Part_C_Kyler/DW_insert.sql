USE CA2DW2A0405;

INSERT INTO DimMember (
    MemberID,
    FullName,
    Gender,
    DateOfBirth,
    Occupation,
    RegistrationDate,
    TierID,
    TierName,
    TierLevel,
    BorrowLimit
)
SELECT
    M.MemberID,
    M.Name,
    M.Gender,
    M.DOB,
    M.Occupation,
    DATE(M.RegistrationDatetime),
    MT.TierID,
    MT.TierName,
    MT.TierLevel,
    MT.BorrowLimit
FROM CA22A0405.Member AS M
INNER JOIN CA22A0405.MembershipTier AS MT
    ON M.TierID = MT.TierID;
    
INSERT INTO DimStaff (
    StaffID,
    StaffName,
    Gender,
    EmploymentType,
    StartDate,
    DepartmentID,
    DepartmentName
)
SELECT
    StaffID,
    Name,
    Gender,
    EmploymentType,
    StartDate,
    CONCAT(
        'D',
        LPAD(
            DENSE_RANK() OVER (ORDER BY Department),
            3,
            '0'
        )
    ) AS DepartmentID,
    Department
FROM CA22A0405.Staff;

INSERT INTO DimBookCopy (
    BookID,
    CopySeqNo,
    Title,
    Author,
    Genre,
    MinimumTierID,
    MinimumTierName,
    MinimumTierLevel
)
SELECT
    BC.BookID,
    BC.CopySeqNo,
    B.Title,
    B.Author,
    B.Genre,
    MT.TierID,
    MT.TierName,
    MT.TierLevel
FROM CA22A0405.BookCopy AS BC
INNER JOIN CA22A0405.Book AS B
    ON BC.BookID = B.BookID
INNER JOIN CA22A0405.MembershipTier AS MT
    ON B.MinTierID = MT.TierID;
    
SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO DimDate (
    FullDate,
    DayOfMonth,
    DayName,
    YearNumber,
    DayOfWeekNumber,
    WeekOfYear,
    MonthNumber,
    MonthName,
    QuarterNumber,
    WeekendFlag
)
WITH RECURSIVE DateSeries AS (
    SELECT DATE('2020-01-01') AS FullDate

    UNION ALL

    SELECT DATE_ADD(FullDate, INTERVAL 1 DAY)
    FROM DateSeries
    WHERE FullDate < '2026-02-04'
)
SELECT
    FullDate,
    DAY(FullDate),
    DAYNAME(FullDate),
    YEAR(FullDate),
    DAYOFWEEK(FullDate),
    WEEK(FullDate, 3),
    MONTH(FullDate),
    MONTHNAME(FullDate),
    QUARTER(FullDate),
    CASE
        WHEN DAYOFWEEK(FullDate) IN (1, 7) THEN 1
        ELSE 0
    END
FROM DateSeries;

INSERT INTO FactLoan (
    MemberKey,
    StaffKey,
    BookCopyKey,
    BorrowDateKey,
    DueDateKey,
    ReturnDateKey,
    BorrowDatetime,
    ReturnDatetime,
    LoanCount,
    LoanDurationDays,
    OverdueDays,
    LateReturnFlag,
    LostBookFlag
)
SELECT
    DM.MemberKey,
    DS.StaffKey,
    DBC.BookCopyKey,
    BorrowDate.DateKey,
    DueDate.DateKey,
    ReturnDate.DateKey,
    L.StartDatetime,
    L.ReturnDatetime,
    1 AS LoanCount,

    DATEDIFF(
        DATE(L.ReturnDatetime),
        DATE(L.StartDatetime)
    ) AS LoanDurationDays,

    GREATEST(
        DATEDIFF(
            DATE(L.ReturnDatetime),
            L.DueDate
        ),
        0
    ) AS OverdueDays,

    CASE
        WHEN DATE(L.ReturnDatetime) > L.DueDate THEN 1
        ELSE 0
    END AS LateReturnFlag,

    CASE
        WHEN BC.Status = 'Lost' THEN 1
        ELSE 0
    END AS LostBookFlag

FROM CA22A0405.Loan AS L

INNER JOIN CA2DW2A0405.DimMember AS DM
    ON L.MemberID = DM.MemberID

INNER JOIN CA2DW2A0405.DimStaff AS DS
    ON L.StaffID = DS.StaffID

INNER JOIN CA2DW2A0405.DimBookCopy AS DBC
    ON L.BookID = DBC.BookID
    AND L.CopySeqNo = DBC.CopySeqNo

INNER JOIN CA22A0405.BookCopy AS BC
    ON L.BookID = BC.BookID
    AND L.CopySeqNo = BC.CopySeqNo

INNER JOIN CA2DW2A0405.DimDate AS BorrowDate
    ON DATE(L.StartDatetime) = BorrowDate.FullDate

INNER JOIN CA2DW2A0405.DimDate AS DueDate
    ON L.DueDate = DueDate.FullDate

INNER JOIN CA2DW2A0405.DimDate AS ReturnDate
    ON DATE(L.ReturnDatetime) = ReturnDate.FullDate

WHERE L.ReturnDatetime IS NOT NULL;