
IF DB_ID('HospitalDB_Task1') IS NULL
    CREATE DATABASE HospitalDB_Task1;
GO

USE HospitalDB_Task1;
GO

DROP TABLE IF EXISTS Billing_T1;
DROP TABLE IF EXISTS Visit_T1;
DROP TABLE IF EXISTS Doctor_T1;
DROP TABLE IF EXISTS Department_T1;
DROP TABLE IF EXISTS Patient_T1;
GO

CREATE TABLE Patient_T1 (
    PatientID INT PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Department_T1 (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Doctor_T1 (
    DoctorID INT PRIMARY KEY,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    FOREIGN KEY (DepartmentID)
        REFERENCES Department_T1(DepartmentID)
);

CREATE TABLE Visit_T1 (
    VisitID INT PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(200) NOT NULL,
    Prescription VARCHAR(255),
    ClinicalNotes VARCHAR(MAX),
    FOREIGN KEY (PatientID)
        REFERENCES Patient_T1(PatientID),
    FOREIGN KEY (DoctorID)
        REFERENCES Doctor_T1(DoctorID)
);

CREATE TABLE Billing_T1 (
    BillingID INT PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    BillAmount DECIMAL(10,2) NOT NULL,
    PaymentStatus VARCHAR(30) DEFAULT 'Open',
    FOREIGN KEY (VisitID)
        REFERENCES Visit_T1(VisitID),
    CHECK (BillAmount >= 0)
);
GO

INSERT INTO Patient_T1 VALUES
(1, 'Arun Kumar', 'Coimbatore'),
(2, 'Priya Sharma', 'Chennai'),
(3, 'Rahul Raj', 'Madurai'),
(4, 'Divya Devi', 'Salem'),
(5, 'Karthik Raja', 'Erode');

INSERT INTO Department_T1 VALUES
(1, 'Cardiology'),
(2, 'Neurology'),
(3, 'Orthopedics'),
(4, 'Dermatology');

INSERT INTO Doctor_T1 VALUES
(1, 'Dr. Kumar', 1),
(2, 'Dr. Priya', 2),
(3, 'Dr. Raj', 3),
(4, 'Dr. Meena', 4);

INSERT INTO Visit_T1 VALUES
(1, 1, 1, '2026-12-01', 'Heart Checkup', 'Regular medication', 'Patient reported chest discomfort'),
(2, 2, 2, '2026-12-02', 'Headache', 'Pain relief medicine', 'Patient reported frequent headaches'),
(3, 3, 3, '2026-12-03', 'Knee Pain', 'Physiotherapy', 'Patient reported knee discomfort'),
(4, 4, 4, '2026-12-04', 'Skin Allergy', 'Skin cream', 'Mild skin irritation observed'),
(5, 5, 1, '2026-12-05', 'Blood Pressure', 'BP medication', 'Blood pressure monitoring advised');

INSERT INTO Billing_T1 VALUES
(1, 1, 2500.00, 'Paid'),
(2, 2, 1500.00, 'Open'),
(3, 3, 3000.00, 'Paid'),
(4, 4, 1200.00, 'Open'),
(5, 5, 2000.00, 'Paid');

SELECT * FROM Patient_T1;
SELECT * FROM Department_T1;
SELECT * FROM Doctor_T1;
SELECT * FROM Visit_T1;
SELECT * FROM Billing_T1;

SELECT
    fk.name AS ForeignKeyName,
    tp.name AS ParentTable,
    cp.name AS ParentColumn,
    tr.name AS ReferencedTable,
    cr.name AS ReferencedColumn
FROM sys.foreign_key_columns fkc
JOIN sys.foreign_keys fk
    ON fkc.constraint_object_id = fk.object_id
JOIN sys.tables tp
    ON fkc.parent_object_id = tp.object_id
JOIN sys.columns cp
    ON fkc.parent_object_id = cp.object_id
    AND fkc.parent_column_id = cp.column_id
JOIN sys.tables tr
    ON fkc.referenced_object_id = tr.object_id
JOIN sys.columns cr
    ON fkc.referenced_object_id = cr.object_id
    AND fkc.referenced_column_id = cr.column_id;

SELECT
    P.PatientID,
    P.PatientName,
    P.Address,
    D.DoctorName,
    DP.DepartmentName,
    V.VisitDate,
    V.Diagnosis,
    V.Prescription,
    B.BillAmount,
    B.PaymentStatus
FROM Visit_T1 V
JOIN Patient_T1 P
    ON V.PatientID = P.PatientID
JOIN Doctor_T1 D
    ON V.DoctorID = D.DoctorID
JOIN Department_T1 DP
    ON D.DepartmentID = DP.DepartmentID
JOIN Billing_T1 B
    ON V.VisitID = B.VisitID;
