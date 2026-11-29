/* =========================================================
   ST1501 CA2
   Task C - Data Warehouse Creation
   Database: CA2DW2A0405
   ========================================================= */

CREATE DATABASE IF NOT EXISTS CA2DW2A0405;

USE CA2DW2A0405;


/* Remove existing tables in the correct order */
DROP TABLE IF EXISTS FactLoan;
DROP TABLE IF EXISTS DimDate;
DROP TABLE IF EXISTS DimBookCopy;
DROP TABLE IF EXISTS DimStaff;
DROP TABLE IF EXISTS DimMember;


/* =========================================================
   Member Dimension
   ========================================================= */

CREATE TABLE DimMember (
    MemberKey INT AUTO_INCREMENT,
    MemberID CHAR(10) NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    Gender CHAR(1) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Occupation VARCHAR(50) NULL,
    RegistrationDate DATE NOT NULL,
    TierID CHAR(10) NOT NULL,
    TierName VARCHAR(20) NOT NULL,
    TierLevel INT NOT NULL,
    BorrowLimit INT NOT NULL,

    PRIMARY KEY (MemberKey),
    UNIQUE KEY UK_DimMember_MemberID (MemberID)
);


/* =========================================================
   Staff Dimension
   ========================================================= */

CREATE TABLE DimStaff (
    StaffKey INT AUTO_INCREMENT,
    StaffID CHAR(10) NOT NULL,
    StaffName VARCHAR(100) NOT NULL,
    Gender CHAR(1) NOT NULL,
    EmploymentType VARCHAR(20) NOT NULL,
    StartDate DATE NOT NULL,
    DepartmentID CHAR(4) NOT NULL,
    DepartmentName VARCHAR(50) NOT NULL,

    PRIMARY KEY (StaffKey),
    UNIQUE KEY UK_DimStaff_StaffID (StaffID)
);


/* =========================================================
   Book Copy Dimension
   ========================================================= */

CREATE TABLE DimBookCopy (
    BookCopyKey INT AUTO_INCREMENT,
    BookID CHAR(10) NOT NULL,
    CopySeqNo INT NOT NULL,
    Title VARCHAR(200) NOT NULL,
    Author VARCHAR(100) NOT NULL,
    Genre VARCHAR(50) NOT NULL,
    MinimumTierID CHAR(10) NOT NULL,
    MinimumTierName VARCHAR(20) NOT NULL,
    MinimumTierLevel INT NOT NULL,

    PRIMARY KEY (BookCopyKey),
    UNIQUE KEY UK_DimBookCopy_BookCopy (
        BookID,
        CopySeqNo
    )
);


/* =========================================================
   Date Dimension
   ========================================================= */

CREATE TABLE DimDate (
    DateKey INT AUTO_INCREMENT,
    FullDate DATE NOT NULL,
    DayOfMonth TINYINT NOT NULL,
    DayName VARCHAR(10) NOT NULL,
    YearNumber SMALLINT NOT NULL,
    DayOfWeekNumber TINYINT NOT NULL,
    WeekOfYear TINYINT NOT NULL,
    MonthNumber TINYINT NOT NULL,
    MonthName VARCHAR(10) NOT NULL,
    QuarterNumber TINYINT NOT NULL,
    WeekendFlag TINYINT NOT NULL,

    PRIMARY KEY (DateKey),
    UNIQUE KEY UK_DimDate_FullDate (FullDate)
);


/* =========================================================
   Loan Fact Table

   Grain:
   One row represents one completed loan transaction
   involving one member and one physical book copy.
   ========================================================= */

CREATE TABLE FactLoan (
    LoanFactKey BIGINT AUTO_INCREMENT,

    MemberKey INT NOT NULL,
    StaffKey INT NOT NULL,
    BookCopyKey INT NOT NULL,

    BorrowDateKey INT NOT NULL,
    DueDateKey INT NOT NULL,
    ReturnDateKey INT NOT NULL,

    BorrowDatetime DATETIME NOT NULL,
    ReturnDatetime DATETIME NOT NULL,

    LoanCount TINYINT NOT NULL DEFAULT 1,
    LoanDurationDays INT NOT NULL,
    OverdueDays INT NOT NULL,
    LateReturnFlag TINYINT NOT NULL,
    LostBookFlag TINYINT NOT NULL,

    PRIMARY KEY (LoanFactKey),

    CONSTRAINT FK_FactLoan_Member
        FOREIGN KEY (MemberKey)
        REFERENCES DimMember(MemberKey),

    CONSTRAINT FK_FactLoan_Staff
        FOREIGN KEY (StaffKey)
        REFERENCES DimStaff(StaffKey),

    CONSTRAINT FK_FactLoan_BookCopy
        FOREIGN KEY (BookCopyKey)
        REFERENCES DimBookCopy(BookCopyKey),

    CONSTRAINT FK_FactLoan_BorrowDate
        FOREIGN KEY (BorrowDateKey)
        REFERENCES DimDate(DateKey),

    CONSTRAINT FK_FactLoan_DueDate
        FOREIGN KEY (DueDateKey)
        REFERENCES DimDate(DateKey),

    CONSTRAINT FK_FactLoan_ReturnDate
        FOREIGN KEY (ReturnDateKey)
        REFERENCES DimDate(DateKey)
);