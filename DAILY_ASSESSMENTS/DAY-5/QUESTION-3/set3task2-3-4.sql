
IF DB_ID('HospitalDB_Tasks234') IS NULL
    CREATE DATABASE HospitalDB_Tasks234;
GO

USE HospitalDB_Tasks234;
GO

DROP TABLE IF EXISTS Billing_T234;
DROP TABLE IF EXISTS Visit_T234;
DROP TABLE IF EXISTS Doctor_T234;
DROP TABLE IF EXISTS Department_T234;
DROP TABLE IF EXISTS Patient_T234;
GO

CREATE TABLE Patient_T234 (
    PatientID INT PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Department_T234 (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Doctor_T234 (
    DoctorID INT PRIMARY KEY,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,

    CONSTRAINT fk_doctor_department_t234
    FOREIGN KEY (DepartmentID)
    REFERENCES Department_T234(DepartmentID)
);

CREATE TABLE Visit_T234 (
    VisitID INT PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(200) NOT NULL,
    Prescription VARCHAR(255),
    ClinicalNotes VARCHAR(MAX),

    CONSTRAINT chk_visit_date_t234
    CHECK (
        VisitDate >= '20000101'
        AND VisitDate <= '20261231'
    ),

    CONSTRAINT fk_visit_patient_t234
    FOREIGN KEY (PatientID)
    REFERENCES Patient_T234(PatientID),

    CONSTRAINT fk_visit_doctor_t234
    FOREIGN KEY (DoctorID)
    REFERENCES Doctor_T234(DoctorID)
);

CREATE TABLE Billing_T234 (
    BillingID INT PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    BillAmount DECIMAL(10,2) NOT NULL,
    PaymentStatus VARCHAR(30) NOT NULL
        CONSTRAINT df_payment_status_t234 DEFAULT 'Open',

    CONSTRAINT chk_bill_amount_t234
    CHECK (BillAmount >= 0),

    CONSTRAINT chk_payment_status_t234
    CHECK (PaymentStatus IN ('Open', 'Paid', 'Pending')),

    CONSTRAINT fk_billing_visit_t234
    FOREIGN KEY (VisitID)
    REFERENCES Visit_T234(VisitID)
);
GO

INSERT INTO Patient_T234 VALUES
(1, 'Arun Kumar', 'Coimbatore'),
(2, 'Priya Sharma', 'Chennai'),
(3, 'Rahul Raj', 'Madurai'),
(4, 'Divya Devi', 'Salem'),
(5, 'Karthik Raja', 'Erode');

INSERT INTO Department_T234 VALUES
(1, 'Cardiology'),
(2, 'Neurology'),
(3, 'Orthopedics'),
(4, 'Dermatology');

INSERT INTO Doctor_T234 VALUES
(1, 'Dr. Kumar', 1),
(2, 'Dr. Priya', 2),
(3, 'Dr. Raj', 3),
(4, 'Dr. Meena', 4);

INSERT INTO Visit_T234 VALUES
(1, 1, 1, '2026-12-01', 'Heart Checkup', 'Regular Medication', 'Chest discomfort'),
(2, 2, 2, '2026-12-05', 'Headache', 'Pain Relief Medicine', 'Frequent headache'),
(3, 3, 3, '2026-11-10', 'Knee Pain', 'Physiotherapy', 'Knee discomfort'),
(4, 4, 4, '2026-12-12', 'Skin Allergy', 'Skin Cream', 'Skin irritation'),
(5, 5, 1, '2026-10-15', 'Blood Pressure', 'BP Medicine', 'BP monitoring');

INSERT INTO Billing_T234 VALUES
(1, 1, 2500.00, 'Paid'),
(2, 2, 1500.00, DEFAULT),
(3, 3, 3000.00, 'Paid'),
(4, 4, 1200.00, 'Open'),
(5, 5, 2000.00, 'Pending');

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
AND TABLE_CATALOG = 'HospitalDB_Tasks234';

SELECT * FROM Patient_T234;
SELECT * FROM Department_T234;
SELECT * FROM Doctor_T234;
SELECT * FROM Visit_T234;
SELECT * FROM Billing_T234;

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_CATALOG = 'HospitalDB_Tasks234';

ALTER TABLE Patient_T234
ADD insurance_id VARCHAR(30);

UPDATE Patient_T234
SET insurance_id = 'INS1001'
WHERE PatientID = 1;

UPDATE Patient_T234
SET insurance_id = 'INS1002'
WHERE PatientID = 2;

UPDATE Patient_T234
SET insurance_id = 'INS1003'
WHERE PatientID = 3;

SELECT * FROM Patient_T234;

EXEC sp_rename 'Patient_T234', 'PatientRecords_T234';

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_CATALOG = 'HospitalDB_Tasks234';

SELECT * FROM PatientRecords_T234;

ALTER TABLE Billing_T234
DROP CONSTRAINT chk_payment_status_t234;

INSERT INTO Billing_T234
VALUES (6, 3, 500.00, 'Under Review');

SELECT * FROM Billing_T234;

INSERT INTO PatientRecords_T234
(PatientID, PatientName, Address, insurance_id)
VALUES
(6, 'Vijay Kumar', 'Tiruppur', 'INS1006');

INSERT INTO Visit_T234
VALUES
(6, 6, 1, '2026-12-15',
 'Heart Checkup',
 'Heart Medication',
 'Regular follow-up');

INSERT INTO Billing_T234
(BillingID, VisitID, BillAmount, PaymentStatus)
VALUES
(7, 6, 3500.00, 'Open');

UPDATE PatientRecords_T234
SET Address = 'Coimbatore'
WHERE PatientID = 6;

UPDATE Billing_T234
SET BillAmount = 4000.00
WHERE BillingID = 7;

DELETE FROM Billing_T234
WHERE BillingID = 5;

SELECT
    P.PatientID,
    P.PatientName,
    V.VisitDate,
    V.Diagnosis
FROM PatientRecords_T234 P
JOIN Visit_T234 V
ON P.PatientID = V.PatientID
WHERE V.VisitDate >= '2026-12-01'
AND V.VisitDate < '2027-01-01';

SELECT
    D.DoctorID,
    D.DoctorName,
    DP.DepartmentName
FROM Doctor_T234 D
JOIN Department_T234 DP
ON D.DepartmentID = DP.DepartmentID
WHERE DP.DepartmentName LIKE '%Cardio%';

SELECT
    P.PatientID,
    P.PatientName,
    P.Address,
    P.insurance_id,
    D.DoctorName,
    DP.DepartmentName,
    V.VisitDate,
    V.Diagnosis,
    V.Prescription,
    B.BillAmount,
    B.PaymentStatus
FROM PatientRecords_T234 P
JOIN Visit_T234 V
ON P.PatientID = V.PatientID
JOIN Doctor_T234 D
ON V.DoctorID = D.DoctorID
JOIN Department_T234 DP
ON D.DepartmentID = DP.DepartmentID
JOIN Billing_T234 B
ON V.VisitID = B.VisitID;

SELECT COUNT(*) AS TotalPatients
FROM PatientRecords_T234;

SELECT COUNT(*) AS TotalDoctors
FROM Doctor_T234;

SELECT COUNT(*) AS TotalVisits
FROM Visit_T234;

SELECT COUNT(*) AS TotalBillingRecords
FROM Billing_T234;
