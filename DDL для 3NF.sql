-- 3NF model DDL 

-- Справочники
-- Справочник статусов заявления
DROP TABLE IF EXISTS dwh.DimApplicationStatuses;
CREATE TABLE dwh.DimApplicationStatuses (
  StatusID SERIAL PRIMARY KEY, -- Первичный ключ
  Code VARCHAR(20) NOT NULL UNIQUE,
  Name VARCHAR(100) NOT NULL,
  Description TEXT NULL
);

-- Справочник статусов заявления
DROP TABLE IF EXISTS dwh.DimDrivingSchools;
CREATE TABLE dwh.DimDrivingSchools (
  SchoolID SERIAL PRIMARY KEY,
  Name VARCHAR(200) NOT NULL,
  Address TEXT NULL,
  Phone VARCHAR(50) NULL,
  Email VARCHAR(100) NULL,
  CreatedAt TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);
-- Справочник кандидатов 
DROP TABLE IF EXISTS dwh.DimApplicants;
CREATE TABLE dwh.DimApplicants (
  ApplicantID BIGSERIAL PRIMARY KEY,
  FirstName VARCHAR(100) NOT NULL,
  LastName VARCHAR(100) NOT NULL,
  MiddleName VARCHAR(100) NULL,
  BirthDate DATE NOT NULL,
  PassportNumber VARCHAR(50) UNIQUE,
  Phone VARCHAR(50) NULL,
  Email VARCHAR(150) NULL,
  CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT now()
);
-- Справочник типов документов 
DROP TABLE IF EXISTS dwh.DimDocType;
CREATE TABLE dwh.DimDocType (
  TypeID SERIAL PRIMARY KEY,
  Code VARCHAR(20) NOT NULL UNIQUE,
  Name VARCHAR(200) NOT NULL,
  Description TEXT NULL
);

-- Документы кандидата
DROP TABLE IF EXISTS dwh.FactDocuments;
CREATE TABLE dwh.FactDocuments (
  DocumentID BIGSERIAL PRIMARY KEY,
  ApplicantID BIGINT NOT NULL REFERENCES DimApplicants(ApplicantID),
  DocID INT NOT NULL REFERENCES DimDocType(TypeID),
  DocNumber VARCHAR(100) NOT NULL,
  IssuedBy VARCHAR(200) NOT NULL,
  IssueDate DATE NOT NULL,
  ExpiryDate DATE NOT NULL
);

-- Инструкторы
DROP TABLE IF EXISTS dwh.DimInstructors;
CREATE TABLE dwh.DimInstructors (
  InstructorID BIGSERIAL PRIMARY KEY,
  SchoolID INT REFERENCES DimDrivingSchools(school_id),
  FirstName VARCHAR(100) NOT NULL,
  LastName VARCHAR(100) NOT NULL,
  LicenseNumber VARCHAR(100),
  HireDate DATE,
  Phone VARCHAR(50)
);

-- Заявление
DROP TABLE IF EXISTS dwh.FactApplications;
CREATE TABLE dwh.FactApplications (
  ApplicationID BIGSERIAL PRIMARY KEY,
  ApplicantID BIGINT NOT NULL REFERENCES DimApplicants(ApplicantID),
  SchoolID INT REFERENCES DimDrivingSchools(SchoolID),
  StatusID INT REFERENCES DimApplicationStatuses(StatusID),
  AppliedAt TIMESTAMP WITH TIME ZONE DEFAULT now(),
  DesiredLicenseCategory VARCHAR(10),
  Notes TEXT
);

-- Занятия / курсы
DROP TABLE IF EXISTS dwh.FactTrainingCourses;
CREATE TABLE dwh.FactTrainingCourses (
  CourseID BIGSERIAL PRIMARY KEY,
  ApplicationID BIGINT NOT NULL REFERENCES FactApplications(ApplicationID),
  InstructorID BIGINT REFERENCES DimInstructors(InstructorID),
  CourseDate TIMESTAMP WITH TIME ZONE NOT NULL,
  DurationMinutes INT,
  Topic VARCHAR(200)
);

-- Справочник типов экзаменов 
DROP TABLE IF EXISTS dwh.DimExamType;
CREATE TABLE dwh.DimDocType (
  ExamTypeID SERIAL PRIMARY KEY,
  Code VARCHAR(20) NOT NULL UNIQUE,
  Name VARCHAR(200) NOT NULL,
  Description TEXT NULL
);
-- Справочник экзаменаторов 
DROP TABLE IF EXISTS dwh.DimExaminer;
CREATE TABLE dwh.DimExaminer (
  ExaminerID BIGSERIAL PRIMARY KEY,
  Name VARCHAR(200) NOT NULL,
  Phone VARCHAR(50) NULL,
  Email VARCHAR(100) NULL,
  CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT now()
);
-- Экзамены
DROP TABLE IF EXISTS dwh.FactExams;
CREATE TABLE dwh.FactExams (
  ExamID BIGSERIAL PRIMARY KEY,
  ApplicationID BIGINT NOT NULL REFERENCES FactApplications(ApplicationID),
  ExamTypeID INT NOT null REFERENCES DimExamType(ExamTypeID),
  ScheduledAt TIMESTAMP WITH TIME ZONE,
  Passed BOOLEAN,
  Score NUMERIC(5,2),
  ExaminerID BIGINT NOT NULL REFERENCES DimExaminer(ExaminerID)
);
-- Справочник методов оплат
DROP TABLE IF EXISTS dwh.DimMethod;
CREATE TABLE dwh.DimMethod(
  MethodID SERIAL PRIMARY KEY,
  Code VARCHAR(20) NOT NULL UNIQUE,
  Name VARCHAR(200) NOT NULL,
  Description TEXT NULL
);
-- Платежи
DROP TABLE IF EXISTS dwh.FactPayments;
CREATE TABLE dwh.FactPayments (
  PaymentID BIGSERIAL PRIMARY KEY,
  ApplicationID BIGINT NOT NULL REFERENCES FactApplications(ApplicationID),
  Amount NUMERIC(12,2) NOT NULL,
  PaidAt TIMESTAMP WITH TIME ZONE DEFAULT now(),
  MethodID BIGINT NOT NULL REFERENCES DimMethod(MethodID),
  TransactionID VARCHAR(200)
);

-- Справочник категорий прав 
DROP TABLE IF EXISTS dwh.DimCategory;
CREATE TABLE dwh.DimCategory(
  CategoryID SERIAL PRIMARY KEY,
  Code VARCHAR(20) NOT NULL UNIQUE,
  Name VARCHAR(200) NOT NULL,
  Description TEXT NULL
);
-- Выданные права
DROP TABLE IF EXISTS dwh.FactLicenses;
CREATE TABLE dwh.FactLicenses (
  LicenseID BIGSERIAL PRIMARY KEY,
  ApplicantID BIGINT NOT NULL REFERENCES DimApplicants(ApplicantID),
  LicenseNumber VARCHAR(100) UNIQUE,
  CategoryID BIGINT NOT NULL REFERENCES DimCategory(CategoryID),
  IssuedAt DATE,
  ValidUntil DATE
);
