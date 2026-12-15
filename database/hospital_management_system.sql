

-- 1. DEPARTMENT
CREATE TABLE Department (
    Department_ID NUMBER PRIMARY KEY,
    Department_Name VARCHAR2(100) NOT NULL,
    Location VARCHAR2(150) NOT NULL
);



-- 2. PATIENT
CREATE TABLE Patient (
    Patient_ID NUMBER PRIMARY KEY,
    Full_Name VARCHAR2(100) NOT NULL,
    Gender VARCHAR2(10) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Phone_Number VARCHAR2(20),
    Address VARCHAR2(200),
    Blood_Group VARCHAR2(5),

    CONSTRAINT chk_patient_gender
        CHECK (Gender IN ('Male', 'Female')),

    CONSTRAINT chk_blood_group
        CHECK (Blood_Group IN
        ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'))
);


-- 3. DOCTOR
CREATE TABLE Doctor (
    Doctor_ID NUMBER PRIMARY KEY,
    Doctor_Name VARCHAR2(100) NOT NULL,
    Specialization VARCHAR2(100) NOT NULL,
    Phone_Number VARCHAR2(20),
    Email VARCHAR2(150),
    Department_ID NUMBER NOT NULL,

    CONSTRAINT fk_doctor_department
        FOREIGN KEY (Department_ID)
        REFERENCES Department(Department_ID)
);


-- 4. USERS
CREATE TABLE Users (
    User_ID NUMBER PRIMARY KEY,
    Username VARCHAR2(50) NOT NULL UNIQUE,
    Password VARCHAR2(100) NOT NULL,
    Role VARCHAR2(20) NOT NULL,
    Doctor_ID NUMBER UNIQUE,

    CONSTRAINT chk_user_role
        CHECK (Role IN ('Admin', 'Receptionist', 'Doctor')),

    CONSTRAINT fk_user_doctor
        FOREIGN KEY (Doctor_ID)
        REFERENCES Doctor(Doctor_ID),

    CONSTRAINT chk_user_doctor_role
        CHECK ((Role = 'Doctor' AND Doctor_ID IS NOT NULL)
            OR (Role <> 'Doctor' AND Doctor_ID IS NULL))
);


-- 5. APPOINTMENT
CREATE TABLE Appointment (
    Appointment_ID NUMBER PRIMARY KEY,
    Patient_ID NUMBER NOT NULL,
    Doctor_ID NUMBER NOT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time VARCHAR2(20) NOT NULL,
    Status VARCHAR2(20) NOT NULL,

    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (Patient_ID)
        REFERENCES Patient(Patient_ID),

    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (Doctor_ID)
        REFERENCES Doctor(Doctor_ID),

    CONSTRAINT chk_appointment_status
        CHECK (Status IN ('Scheduled', 'Completed', 'Cancelled'))
);


-- 6. PRESCRIPTION
CREATE TABLE Prescription (
    Prescription_ID NUMBER PRIMARY KEY,
    Patient_ID NUMBER NOT NULL,
    Doctor_ID NUMBER NOT NULL,
    Prescription_Date DATE NOT NULL,

    CONSTRAINT fk_prescription_patient
        FOREIGN KEY (Patient_ID)
        REFERENCES Patient(Patient_ID),

    CONSTRAINT fk_prescription_doctor
        FOREIGN KEY (Doctor_ID)
        REFERENCES Doctor(Doctor_ID)
);


-- 7. MEDICINE
CREATE TABLE Medicine (
    Medicine_ID NUMBER PRIMARY KEY,
    Medicine_Name VARCHAR2(100) NOT NULL,
    Quantity NUMBER NOT NULL,
    Unit_Price NUMBER(10,2) NOT NULL,
    Expiry_Date DATE NOT NULL,

    CONSTRAINT chk_medicine_quantity
        CHECK (Quantity >= 0),

    CONSTRAINT chk_medicine_price
        CHECK (Unit_Price >= 0)
);


-- 8. PRESCRIPTION_MEDICINE
CREATE TABLE Prescription_Medicine (
    Prescription_ID NUMBER,
    Medicine_ID NUMBER,

    CONSTRAINT pk_prescription_medicine
        PRIMARY KEY (Prescription_ID, Medicine_ID),

    CONSTRAINT fk_pm_prescription
        FOREIGN KEY (Prescription_ID)
        REFERENCES Prescription(Prescription_ID),

    CONSTRAINT fk_pm_medicine
        FOREIGN KEY (Medicine_ID)
        REFERENCES Medicine(Medicine_ID)
);


-- 9. PAYMENT
CREATE TABLE Payment (
    Payment_ID NUMBER PRIMARY KEY,
    Patient_ID NUMBER NOT NULL,
    Amount NUMBER(10,2) NOT NULL,
    Payment_Date DATE NOT NULL,
    Payment_Method VARCHAR2(20) NOT NULL,
    Payment_Status VARCHAR2(20) NOT NULL,

    CONSTRAINT fk_payment_patient
        FOREIGN KEY (Patient_ID)
        REFERENCES Patient(Patient_ID),

    CONSTRAINT chk_payment_amount
        CHECK (Amount >= 0),

    CONSTRAINT chk_payment_method
        CHECK (Payment_Method IN ('Cash', 'Card')),

    CONSTRAINT chk_payment_status
        CHECK (Payment_Status IN ('Paid', 'Pending'))
);


-- 10. EXPENSE
CREATE TABLE Expense (
    Expense_ID NUMBER PRIMARY KEY,
    Expense_Category VARCHAR2(100) NOT NULL,
    Description VARCHAR2(300),
    Amount NUMBER(10,2) NOT NULL,
    Expense_Date DATE NOT NULL,
    Payment_Method VARCHAR2(20) NOT NULL,
    Payment_Status VARCHAR2(20) NOT NULL,
    User_ID NUMBER NOT NULL,

    CONSTRAINT fk_expense_user
        FOREIGN KEY (User_ID)
        REFERENCES Users(User_ID),

    CONSTRAINT chk_expense_amount
        CHECK (Amount >= 0),

    CONSTRAINT chk_expense_method
        CHECK (Payment_Method IN ('Cash', 'Card', 'Bank Transfer')),

    CONSTRAINT chk_expense_status
        CHECK (Payment_Status IN ('Paid', 'Pending'))
);


INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (1, 'Cardiology', 'Building A - First Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (2, 'Emergency', 'Building A - Ground Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (3, 'Pediatrics', 'Building B - First Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (4, 'Surgery', 'Building B - Second Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (5, 'General Medicine', 'Building A - Second Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (6, 'New Stock', 'Building D - Fourth Floor');


-- 10 additional departments

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (7, 'Neurology', 'Building C - First Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (8, 'Orthopedics', 'Building C - Second Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (9, 'Dermatology', 'Building C - Third Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (10, 'Ophthalmology', 'Building D - First Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (11, 'ENT', 'Building D - Second Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (12, 'Gynecology', 'Building D - Third Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (13, 'Radiology', 'Building E - First Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (14, 'Oncology', 'Building E - Second Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (15, 'Urology', 'Building E - Third Floor');

INSERT INTO Department
    (Department_ID, Department_Name, Location)
VALUES
    (16, 'Psychiatry', 'Building F - First Floor');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1001, 'Ahmad Khan', 'Male',
     DATE '1995-03-15', '0701234567',
     'Kandahar City', 'O+');
     
     
     
INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1001, 'Habibullah', 'Male',
     DATE '2003-11-25', '0796386159',
     'Kandahar City', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1002, 'Maryam Ahmadi', 'Female',
     DATE '1998-07-21', '0702345678',
     'Kandahar City', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1003, 'Mohammad Omar', 'Male',
     DATE '1990-11-05', '0703456789',
     'Daman, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1004, 'Fatima Noori', 'Female',
     DATE '2001-02-18', '0704567890',
     'Aino Mina, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1005, 'Abdul Rahman', 'Male',
     DATE '1987-09-30', '0705678901',
     'Arghandab, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1006, 'Zainab Ahmadzai', 'Female',
     DATE '1996-12-12', '0706789012',
     'Kandahar City', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1007, 'Hamidullah Safi', 'Male',
     DATE '1982-06-08', '0707890123',
     'Panjwai, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1008, 'Sakina Mohammadi', 'Female',
     DATE '2000-10-25', '0708901234',
     'Kandahar City', 'O+');


-- Additional Afghan patients: 361 rows (total Patient INSERT rows: 370)
INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1009, 'Ahmad Khan', 'Male', DATE '1945-01-01', '0707990271', 'Kandahar City, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1010, 'Farzana Waziri', 'Female', DATE '1958-08-12', '0717998190', 'Injil, Herat', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1011, 'Ehsanullah', 'Male', DATE '1971-03-23', '0728006109', 'Kunduz City, Kunduz', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1012, 'Fatima Noori', 'Female', DATE '1984-10-06', '0738014028', 'Sheberghan, Jawzjan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1013, 'Jamaluddin', 'Male', DATE '1997-05-17', '0748021947', 'Pul-e-Alam, Logar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1014, 'Rohullah', 'Male', DATE '2010-12-28', '0758029866', 'Spin Boldak, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1015, 'Sakina Mohammadi', 'Female', DATE '1949-07-11', '0768037785', 'Lashkargah, Helmand', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1016, 'Azizullah', 'Male', DATE '1962-02-22', '0778045704', 'Charikar, Parwan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1017, 'Palwasha', 'Female', DATE '1975-09-05', '0788053623', 'Aybak, Samangan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1018, 'Zabihullah', 'Male', DATE '1988-04-16', '0798061542', 'Daman, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1019, 'Sher Mohammad', 'Male', DATE '2001-11-27', '0708069461', 'Jalalabad, Nangarhar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1020, 'Khadija Ahmad', 'Female', DATE '2014-06-10', '0718077380', 'Baghlan City, Baghlan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1021, 'Mohammad Nabi', 'Male', DATE '1953-01-21', '0728085299', 'Gardez, Paktia', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1022, 'Gulalai', 'Female', DATE '1966-08-04', '0738093218', 'Tirin Kot, Uruzgan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1023, 'Abdul Basir', 'Male', DATE '1979-03-15', '0748101137', 'Kabul City, Kabul', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1024, 'Abdul Qadir', 'Male', DATE '1992-10-26', '0758109056', 'Nad Ali, Helmand', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1025, 'Marzia Noori', 'Female', DATE '2005-05-09', '0768116975', 'Farah City, Farah', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1026, 'Zabihullah', 'Male', DATE '2018-12-20', '0778124894', 'Mahmud Raqi, Kapisa', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1027, 'Roya Ahmad', 'Female', DATE '1957-07-03', '0788132813', 'Aino Mina, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1028, 'Nasir Ahmad', 'Male', DATE '1970-02-14', '0798140732', 'Behsud, Nangarhar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1029, 'Mohammad Nabi', 'Male', DATE '1983-09-25', '0708148651', 'Faizabad, Badakhshan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1030, 'Mahjabin', 'Female', DATE '1996-04-08', '0718156570', 'Khost City, Khost', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1031, 'Shahidullah', 'Male', DATE '2009-11-19', '0728164489', 'Firozkoh, Ghor', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1032, 'Laila Hamidi', 'Female', DATE '1948-06-02', '0738172408', 'Deh Sabz, Kabul', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1033, 'Abdul Rahman', 'Male', DATE '1961-01-13', '0748180327', 'Andar, Ghazni', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1034, 'Khalid Rahimi', 'Male', DATE '1974-08-24', '0758188246', 'Zaranj, Nimroz', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1035, 'Farzana Waziri', 'Female', DATE '1987-03-07', '0768196165', 'Asadabad, Kunar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1036, 'Wali Mohammad', 'Male', DATE '2000-10-18', '0778204084', 'Arghandab, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1037, 'Fatima Noori', 'Female', DATE '2013-05-01', '0788212003', 'Dawlatabad, Balkh', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1038, 'Hekmatullah', 'Male', DATE '1952-12-12', '0798219922', 'Pul-e-Khumri, Baghlan', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1039, 'Noor Ahmad', 'Male', DATE '1965-07-23', '0708227841', 'Qalat, Zabul', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1040, 'Sakina Mohammadi', 'Female', DATE '1978-02-06', '0718235760', 'Chaghcharan, Ghor', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1041, 'Abdul Rahman', 'Male', DATE '1991-09-17', '0728243679', 'Injil, Herat', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1042, 'Palwasha', 'Female', DATE '2004-04-28', '0738251598', 'Kunduz City, Kunduz', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1043, 'Obaidullah', 'Male', DATE '2017-11-11', '0748259517', 'Sheberghan, Jawzjan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1044, 'Wali Mohammad', 'Male', DATE '1956-06-22', '0758267436', 'Mehtarlam, Laghman', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1045, 'Khadija Ahmad', 'Female', DATE '1969-01-05', '0768275355', 'Spin Boldak, Kandahar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1046, 'Sardar Mohammad', 'Male', DATE '1982-08-16', '0778283274', 'Lashkargah, Helmand', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1047, 'Gulalai', 'Female', DATE '1995-03-27', '0788291193', 'Charikar, Parwan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1048, 'Ehsanullah', 'Male', DATE '2008-10-10', '0798299112', 'Maimana, Faryab', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1049, 'Hamidullah Safi', 'Male', DATE '1947-05-21', '0708307031', 'Daman, Kandahar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1050, 'Marzia Noori', 'Female', DATE '1960-12-04', '0718314950', 'Jalalabad, Nangarhar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1051, 'Rohullah', 'Male', DATE '1973-07-15', '0728322869', 'Baghlan City, Baghlan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1052, 'Roya Ahmad', 'Female', DATE '1986-02-26', '0738330788', 'Sar-e-Pul City, Sar-e-Pul', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1053, 'Habib Rahman', 'Male', DATE '1999-09-09', '0748338707', 'Tirin Kot, Uruzgan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1054, 'Ahmad Khan', 'Male', DATE '2012-04-20', '0758346626', 'Kabul City, Kabul', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1055, 'Mahjabin', 'Female', DATE '1951-11-03', '0768354545', 'Nad Ali, Helmand', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1056, 'Ehsanullah', 'Male', DATE '1964-06-14', '0778362464', 'Bamyan City, Bamyan', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1057, 'Laila Hamidi', 'Female', DATE '1977-01-25', '0788370383', 'Mahmud Raqi, Kapisa', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1058, 'Jamaluddin', 'Male', DATE '1990-08-08', '0798378302', 'Aino Mina, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1059, 'Rohullah', 'Male', DATE '2003-03-19', '0708386221', 'Behsud, Nangarhar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1060, 'Farzana Waziri', 'Female', DATE '2016-10-02', '0718394140', 'Taloqan, Takhar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1061, 'Azizullah', 'Male', DATE '1955-05-13', '0728402059', 'Khost City, Khost', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1062, 'Fatima Noori', 'Female', DATE '1968-12-24', '0738409978', 'Firozkoh, Ghor', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1063, 'Zabihullah', 'Male', DATE '1981-07-07', '0748417897', 'Deh Sabz, Kabul', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1064, 'Sher Mohammad', 'Male', DATE '1994-02-18', '0758425816', 'Ghazni City, Ghazni', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1065, 'Sakina Mohammadi', 'Female', DATE '2007-09-01', '0768433735', 'Zaranj, Nimroz', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1066, 'Mohammad Nabi', 'Male', DATE '1946-04-12', '0778441654', 'Asadabad, Kunar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1067, 'Palwasha', 'Female', DATE '1959-11-23', '0788449573', 'Arghandab, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1068, 'Abdul Basir', 'Male', DATE '1972-06-06', '0798457492', 'Mazar-e-Sharif, Balkh', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1069, 'Abdul Qadir', 'Male', DATE '1985-01-17', '0708465411', 'Pul-e-Khumri, Baghlan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1070, 'Khadija Ahmad', 'Female', DATE '1998-08-28', '0718473330', 'Qalat, Zabul', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1071, 'Zabihullah', 'Male', DATE '2011-03-11', '0728481249', 'Chaghcharan, Ghor', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1072, 'Gulalai', 'Female', DATE '1950-10-22', '0738489168', 'Herat City, Herat', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1073, 'Nasir Ahmad', 'Male', DATE '1963-05-05', '0748497087', 'Kunduz City, Kunduz', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1074, 'Mohammad Nabi', 'Male', DATE '1976-12-16', '0758505006', 'Sheberghan, Jawzjan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1075, 'Marzia Noori', 'Female', DATE '1989-07-27', '0768512925', 'Mehtarlam, Laghman', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1076, 'Shahidullah', 'Male', DATE '2002-02-10', '0778520844', 'Panjwai, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1077, 'Roya Ahmad', 'Female', DATE '2015-09-21', '0788528763', 'Lashkargah, Helmand', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1078, 'Abdul Rahman', 'Male', DATE '1954-04-04', '0798536682', 'Charikar, Parwan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1079, 'Khalid Rahimi', 'Male', DATE '1967-11-15', '0708544601', 'Maimana, Faryab', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1080, 'Mahjabin', 'Female', DATE '1980-06-26', '0718552520', 'Kandahar City, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1081, 'Wali Mohammad', 'Male', DATE '1993-01-09', '0728560439', 'Jalalabad, Nangarhar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1082, 'Laila Hamidi', 'Female', DATE '2006-08-20', '0738568358', 'Baghlan City, Baghlan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1083, 'Hekmatullah', 'Male', DATE '1945-03-03', '0748576277', 'Sar-e-Pul City, Sar-e-Pul', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1084, 'Noor Ahmad', 'Male', DATE '1958-10-14', '0758584196', 'Pul-e-Alam, Logar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1085, 'Farzana Waziri', 'Female', DATE '1971-05-25', '0768592115', 'Kabul City, Kabul', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1086, 'Abdul Rahman', 'Male', DATE '1984-12-08', '0778600034', 'Nad Ali, Helmand', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1087, 'Fatima Noori', 'Female', DATE '1997-07-19', '0788607953', 'Bamyan City, Bamyan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1088, 'Obaidullah', 'Male', DATE '2010-02-02', '0798615872', 'Aybak, Samangan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1089, 'Wali Mohammad', 'Male', DATE '1949-09-13', '0708623791', 'Aino Mina, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1090, 'Sakina Mohammadi', 'Female', DATE '1962-04-24', '0718631710', 'Behsud, Nangarhar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1091, 'Sardar Mohammad', 'Male', DATE '1975-11-07', '0728639629', 'Taloqan, Takhar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1092, 'Palwasha', 'Female', DATE '1988-06-18', '0738647548', 'Gardez, Paktia', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1093, 'Ehsanullah', 'Male', DATE '2001-01-01', '0748655467', 'Firozkoh, Ghor', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1094, 'Hamidullah Safi', 'Male', DATE '2014-08-12', '0758663386', 'Deh Sabz, Kabul', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1095, 'Khadija Ahmad', 'Female', DATE '1953-03-23', '0768671305', 'Ghazni City, Ghazni', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1096, 'Rohullah', 'Male', DATE '1966-10-06', '0778679224', 'Farah City, Farah', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1097, 'Gulalai', 'Female', DATE '1979-05-17', '0788687143', 'Asadabad, Kunar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1098, 'Habib Rahman', 'Male', DATE '1992-12-28', '0798695062', 'Arghandab, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1099, 'Ahmad Khan', 'Male', DATE '2005-07-11', '0708702981', 'Mazar-e-Sharif, Balkh', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1100, 'Marzia Noori', 'Female', DATE '2018-02-22', '0718710900', 'Faizabad, Badakhshan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1101, 'Ehsanullah', 'Male', DATE '1957-09-05', '0728718819', 'Qalat, Zabul', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1102, 'Roya Ahmad', 'Female', DATE '1970-04-16', '0738726738', 'Chaghcharan, Ghor', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1103, 'Jamaluddin', 'Male', DATE '1983-11-27', '0748734657', 'Herat City, Herat', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1104, 'Rohullah', 'Male', DATE '1996-06-10', '0758742576', 'Andar, Ghazni', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1105, 'Mahjabin', 'Female', DATE '2009-01-21', '0768750495', 'Sheberghan, Jawzjan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1106, 'Azizullah', 'Male', DATE '1948-08-04', '0778758414', 'Mehtarlam, Laghman', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1107, 'Laila Hamidi', 'Female', DATE '1961-03-15', '0788766333', 'Panjwai, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1108, 'Zabihullah', 'Male', DATE '1974-10-26', '0798774252', 'Dawlatabad, Balkh', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1109, 'Sher Mohammad', 'Male', DATE '1987-05-09', '0708782171', 'Charikar, Parwan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1110, 'Farzana Waziri', 'Female', DATE '2000-12-20', '0718790090', 'Maimana, Faryab', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1111, 'Mohammad Nabi', 'Male', DATE '2013-07-03', '0728798009', 'Kandahar City, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1112, 'Fatima Noori', 'Female', DATE '1952-02-14', '0738805928', 'Injil, Herat', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1113, 'Abdul Basir', 'Male', DATE '1965-09-25', '0748813847', 'Baghlan City, Baghlan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1114, 'Abdul Qadir', 'Male', DATE '1978-04-08', '0758821766', 'Sar-e-Pul City, Sar-e-Pul', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1115, 'Sakina Mohammadi', 'Female', DATE '1991-11-19', '0768829685', 'Pul-e-Alam, Logar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1116, 'Zabihullah', 'Male', DATE '2004-06-02', '0778837604', 'Spin Boldak, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1117, 'Palwasha', 'Female', DATE '2017-01-13', '0788845523', 'Nad Ali, Helmand', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1118, 'Nasir Ahmad', 'Male', DATE '1956-08-24', '0798853442', 'Bamyan City, Bamyan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1119, 'Mohammad Nabi', 'Male', DATE '1969-03-07', '0708861361', 'Aybak, Samangan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1120, 'Khadija Ahmad', 'Female', DATE '1982-10-18', '0718869280', 'Daman, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1121, 'Shahidullah', 'Male', DATE '1995-05-01', '0728877199', 'Behsud, Nangarhar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1122, 'Gulalai', 'Female', DATE '2008-12-12', '0738885118', 'Taloqan, Takhar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1123, 'Abdul Rahman', 'Male', DATE '1947-07-23', '0748893037', 'Gardez, Paktia', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1124, 'Khalid Rahimi', 'Male', DATE '1960-02-06', '0758900956', 'Tirin Kot, Uruzgan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1125, 'Marzia Noori', 'Female', DATE '1973-09-17', '0768908875', 'Deh Sabz, Kabul', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1126, 'Wali Mohammad', 'Male', DATE '1986-04-28', '0778916794', 'Ghazni City, Ghazni', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1127, 'Roya Ahmad', 'Female', DATE '1999-11-11', '0788924713', 'Farah City, Farah', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1128, 'Hekmatullah', 'Male', DATE '2012-06-22', '0798932632', 'Mahmud Raqi, Kapisa', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1129, 'Noor Ahmad', 'Male', DATE '1951-01-05', '0708940551', 'Arghandab, Kandahar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1130, 'Mahjabin', 'Female', DATE '1964-08-16', '0718948470', 'Mazar-e-Sharif, Balkh', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1131, 'Abdul Rahman', 'Male', DATE '1977-03-27', '0728956389', 'Faizabad, Badakhshan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1132, 'Laila Hamidi', 'Female', DATE '1990-10-10', '0738964308', 'Khost City, Khost', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1133, 'Obaidullah', 'Male', DATE '2003-05-21', '0748972227', 'Chaghcharan, Ghor', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1134, 'Wali Mohammad', 'Male', DATE '2016-12-04', '0758980146', 'Herat City, Herat', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1135, 'Farzana Waziri', 'Female', DATE '1955-07-15', '0768988065', 'Andar, Ghazni', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1136, 'Sardar Mohammad', 'Male', DATE '1968-02-26', '0778995984', 'Zaranj, Nimroz', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1137, 'Fatima Noori', 'Female', DATE '1981-09-09', '0789003903', 'Mehtarlam, Laghman', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1138, 'Ehsanullah', 'Male', DATE '1994-04-20', '0799011822', 'Panjwai, Kandahar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1139, 'Hamidullah Safi', 'Male', DATE '2007-11-03', '0709019741', 'Dawlatabad, Balkh', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1140, 'Sakina Mohammadi', 'Female', DATE '1946-06-14', '0719027660', 'Pul-e-Khumri, Baghlan', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1141, 'Rohullah', 'Male', DATE '1959-01-25', '0729035579', 'Maimana, Faryab', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1142, 'Palwasha', 'Female', DATE '1972-08-08', '0739043498', 'Kandahar City, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1143, 'Habib Rahman', 'Male', DATE '1985-03-19', '0749051417', 'Injil, Herat', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1144, 'Ahmad Khan', 'Male', DATE '1998-10-02', '0759059336', 'Kunduz City, Kunduz', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1145, 'Khadija Ahmad', 'Female', DATE '2011-05-13', '0769067255', 'Sar-e-Pul City, Sar-e-Pul', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1146, 'Ehsanullah', 'Male', DATE '1950-12-24', '0779075174', 'Pul-e-Alam, Logar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1147, 'Gulalai', 'Female', DATE '1963-07-07', '0789083093', 'Spin Boldak, Kandahar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1148, 'Jamaluddin', 'Male', DATE '1976-02-18', '0799091012', 'Lashkargah, Helmand', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1149, 'Rohullah', 'Male', DATE '1989-09-01', '0709098931', 'Bamyan City, Bamyan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1150, 'Marzia Noori', 'Female', DATE '2002-04-12', '0719106850', 'Aybak, Samangan', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1151, 'Azizullah', 'Male', DATE '2015-11-23', '0729114769', 'Daman, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1152, 'Roya Ahmad', 'Female', DATE '1954-06-06', '0739122688', 'Jalalabad, Nangarhar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1153, 'Zabihullah', 'Male', DATE '1967-01-17', '0749130607', 'Taloqan, Takhar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1154, 'Sher Mohammad', 'Male', DATE '1980-08-28', '0759138526', 'Gardez, Paktia', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1155, 'Mahjabin', 'Female', DATE '1993-03-11', '0769146445', 'Tirin Kot, Uruzgan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1156, 'Mohammad Nabi', 'Male', DATE '2006-10-22', '0779154364', 'Kabul City, Kabul', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1157, 'Laila Hamidi', 'Female', DATE '1945-05-05', '0789162283', 'Ghazni City, Ghazni', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1158, 'Abdul Basir', 'Male', DATE '1958-12-16', '0799170202', 'Farah City, Farah', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1159, 'Abdul Qadir', 'Male', DATE '1971-07-27', '0709178121', 'Mahmud Raqi, Kapisa', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1160, 'Farzana Waziri', 'Female', DATE '1984-02-10', '0719186040', 'Aino Mina, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1161, 'Zabihullah', 'Male', DATE '1997-09-21', '0729193959', 'Mazar-e-Sharif, Balkh', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1162, 'Fatima Noori', 'Female', DATE '2010-04-04', '0739201878', 'Faizabad, Badakhshan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1163, 'Nasir Ahmad', 'Male', DATE '1949-11-15', '0749209797', 'Khost City, Khost', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1164, 'Mohammad Nabi', 'Male', DATE '1962-06-26', '0759217716', 'Firozkoh, Ghor', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1165, 'Sakina Mohammadi', 'Female', DATE '1975-01-09', '0769225635', 'Herat City, Herat', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1166, 'Shahidullah', 'Male', DATE '1988-08-20', '0779233554', 'Andar, Ghazni', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1167, 'Palwasha', 'Female', DATE '2001-03-03', '0789241473', 'Zaranj, Nimroz', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1168, 'Abdul Rahman', 'Male', DATE '2014-10-14', '0799249392', 'Asadabad, Kunar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1169, 'Khalid Rahimi', 'Male', DATE '1953-05-25', '0709257311', 'Panjwai, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1170, 'Khadija Ahmad', 'Female', DATE '1966-12-08', '0719265230', 'Dawlatabad, Balkh', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1171, 'Wali Mohammad', 'Male', DATE '1979-07-19', '0729273149', 'Pul-e-Khumri, Baghlan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1172, 'Gulalai', 'Female', DATE '1992-02-02', '0739281068', 'Qalat, Zabul', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1173, 'Hekmatullah', 'Male', DATE '2005-09-13', '0749288987', 'Kandahar City, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1174, 'Noor Ahmad', 'Male', DATE '2018-04-24', '0759296906', 'Injil, Herat', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1175, 'Marzia Noori', 'Female', DATE '1957-11-07', '0769304825', 'Kunduz City, Kunduz', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1176, 'Abdul Rahman', 'Male', DATE '1970-06-18', '0779312744', 'Sheberghan, Jawzjan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1177, 'Roya Ahmad', 'Female', DATE '1983-01-01', '0789320663', 'Pul-e-Alam, Logar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1178, 'Obaidullah', 'Male', DATE '1996-08-12', '0799328582', 'Spin Boldak, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1179, 'Wali Mohammad', 'Male', DATE '2009-03-23', '0709336501', 'Lashkargah, Helmand', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1180, 'Mahjabin', 'Female', DATE '1948-10-06', '0719344420', 'Charikar, Parwan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1181, 'Sardar Mohammad', 'Male', DATE '1961-05-17', '0729352339', 'Aybak, Samangan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1182, 'Laila Hamidi', 'Female', DATE '1974-12-28', '0739360258', 'Daman, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1183, 'Ehsanullah', 'Male', DATE '1987-07-11', '0749368177', 'Jalalabad, Nangarhar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1184, 'Hamidullah Safi', 'Male', DATE '2000-02-22', '0759376096', 'Baghlan City, Baghlan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1185, 'Farzana Waziri', 'Female', DATE '2013-09-05', '0769384015', 'Gardez, Paktia', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1186, 'Rohullah', 'Male', DATE '1952-04-16', '0779391934', 'Tirin Kot, Uruzgan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1187, 'Fatima Noori', 'Female', DATE '1965-11-27', '0789399853', 'Kabul City, Kabul', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1188, 'Habib Rahman', 'Male', DATE '1978-06-10', '0799407772', 'Nad Ali, Helmand', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1189, 'Ahmad Khan', 'Male', DATE '1991-01-21', '0709415691', 'Farah City, Farah', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1190, 'Sakina Mohammadi', 'Female', DATE '2004-08-04', '0719423610', 'Mahmud Raqi, Kapisa', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1191, 'Ehsanullah', 'Male', DATE '2017-03-15', '0729431529', 'Aino Mina, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1192, 'Palwasha', 'Female', DATE '1956-10-26', '0739439448', 'Behsud, Nangarhar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1193, 'Jamaluddin', 'Male', DATE '1969-05-09', '0749447367', 'Faizabad, Badakhshan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1194, 'Rohullah', 'Male', DATE '1982-12-20', '0759455286', 'Khost City, Khost', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1195, 'Khadija Ahmad', 'Female', DATE '1995-07-03', '0769463205', 'Firozkoh, Ghor', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1196, 'Azizullah', 'Male', DATE '2008-02-14', '0779471124', 'Deh Sabz, Kabul', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1197, 'Gulalai', 'Female', DATE '1947-09-25', '0789479043', 'Andar, Ghazni', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1198, 'Zabihullah', 'Male', DATE '1960-04-08', '0799486962', 'Zaranj, Nimroz', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1199, 'Sher Mohammad', 'Male', DATE '1973-11-19', '0709494881', 'Asadabad, Kunar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1200, 'Marzia Noori', 'Female', DATE '1986-06-02', '0719502800', 'Arghandab, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1201, 'Mohammad Nabi', 'Male', DATE '1999-01-13', '0729510719', 'Dawlatabad, Balkh', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1202, 'Roya Ahmad', 'Female', DATE '2012-08-24', '0739518638', 'Pul-e-Khumri, Baghlan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1203, 'Abdul Basir', 'Male', DATE '1951-03-07', '0749526557', 'Qalat, Zabul', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1204, 'Abdul Qadir', 'Male', DATE '1964-10-18', '0759534476', 'Chaghcharan, Ghor', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1205, 'Mahjabin', 'Female', DATE '1977-05-01', '0769542395', 'Injil, Herat', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1206, 'Zabihullah', 'Male', DATE '1990-12-12', '0779550314', 'Kunduz City, Kunduz', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1207, 'Laila Hamidi', 'Female', DATE '2003-07-23', '0789558233', 'Sheberghan, Jawzjan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1208, 'Nasir Ahmad', 'Male', DATE '2016-02-06', '0799566152', 'Mehtarlam, Laghman', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1209, 'Mohammad Nabi', 'Male', DATE '1955-09-17', '0709574071', 'Spin Boldak, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1210, 'Farzana Waziri', 'Female', DATE '1968-04-28', '0719581990', 'Lashkargah, Helmand', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1211, 'Shahidullah', 'Male', DATE '1981-11-11', '0729589909', 'Charikar, Parwan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1212, 'Fatima Noori', 'Female', DATE '1994-06-22', '0739597828', 'Maimana, Faryab', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1213, 'Abdul Rahman', 'Male', DATE '2007-01-05', '0749605747', 'Daman, Kandahar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1214, 'Khalid Rahimi', 'Male', DATE '1946-08-16', '0759613666', 'Jalalabad, Nangarhar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1215, 'Sakina Mohammadi', 'Female', DATE '1959-03-27', '0769621585', 'Baghlan City, Baghlan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1216, 'Wali Mohammad', 'Male', DATE '1972-10-10', '0779629504', 'Sar-e-Pul City, Sar-e-Pul', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1217, 'Palwasha', 'Female', DATE '1985-05-21', '0789637423', 'Tirin Kot, Uruzgan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1218, 'Hekmatullah', 'Male', DATE '1998-12-04', '0799645342', 'Kabul City, Kabul', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1219, 'Noor Ahmad', 'Male', DATE '2011-07-15', '0709653261', 'Nad Ali, Helmand', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1220, 'Khadija Ahmad', 'Female', DATE '1950-02-26', '0719661180', 'Bamyan City, Bamyan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1221, 'Abdul Rahman', 'Male', DATE '1963-09-09', '0729669099', 'Mahmud Raqi, Kapisa', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1222, 'Gulalai', 'Female', DATE '1976-04-20', '0739677018', 'Aino Mina, Kandahar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1223, 'Obaidullah', 'Male', DATE '1989-11-03', '0749684937', 'Behsud, Nangarhar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1224, 'Wali Mohammad', 'Male', DATE '2002-06-14', '0759692856', 'Taloqan, Takhar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1225, 'Marzia Noori', 'Female', DATE '2015-01-25', '0769700775', 'Khost City, Khost', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1226, 'Sardar Mohammad', 'Male', DATE '1954-08-08', '0779708694', 'Firozkoh, Ghor', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1227, 'Roya Ahmad', 'Female', DATE '1967-03-19', '0789716613', 'Deh Sabz, Kabul', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1228, 'Ehsanullah', 'Male', DATE '1980-10-02', '0799724532', 'Ghazni City, Ghazni', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1229, 'Hamidullah Safi', 'Male', DATE '1993-05-13', '0709732451', 'Zaranj, Nimroz', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1230, 'Mahjabin', 'Female', DATE '2006-12-24', '0719740370', 'Asadabad, Kunar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1231, 'Rohullah', 'Male', DATE '1945-07-07', '0729748289', 'Arghandab, Kandahar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1232, 'Laila Hamidi', 'Female', DATE '1958-02-18', '0739756208', 'Mazar-e-Sharif, Balkh', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1233, 'Habib Rahman', 'Male', DATE '1971-09-01', '0749764127', 'Pul-e-Khumri, Baghlan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1234, 'Ahmad Khan', 'Male', DATE '1984-04-12', '0759772046', 'Qalat, Zabul', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1235, 'Farzana Waziri', 'Female', DATE '1997-11-23', '0769779965', 'Chaghcharan, Ghor', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1236, 'Ehsanullah', 'Male', DATE '2010-06-06', '0779787884', 'Herat City, Herat', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1237, 'Fatima Noori', 'Female', DATE '1949-01-17', '0789795803', 'Kunduz City, Kunduz', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1238, 'Jamaluddin', 'Male', DATE '1962-08-28', '0799803722', 'Sheberghan, Jawzjan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1239, 'Rohullah', 'Male', DATE '1975-03-11', '0709811641', 'Mehtarlam, Laghman', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1240, 'Sakina Mohammadi', 'Female', DATE '1988-10-22', '0719819560', 'Panjwai, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1241, 'Azizullah', 'Male', DATE '2001-05-05', '0729827479', 'Lashkargah, Helmand', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1242, 'Palwasha', 'Female', DATE '2014-12-16', '0739835398', 'Charikar, Parwan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1243, 'Zabihullah', 'Male', DATE '1953-07-27', '0749843317', 'Maimana, Faryab', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1244, 'Sher Mohammad', 'Male', DATE '1966-02-10', '0759851236', 'Kandahar City, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1245, 'Khadija Ahmad', 'Female', DATE '1979-09-21', '0769859155', 'Jalalabad, Nangarhar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1246, 'Mohammad Nabi', 'Male', DATE '1992-04-04', '0779867074', 'Baghlan City, Baghlan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1247, 'Gulalai', 'Female', DATE '2005-11-15', '0789874993', 'Sar-e-Pul City, Sar-e-Pul', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1248, 'Abdul Basir', 'Male', DATE '2018-06-26', '0799882912', 'Pul-e-Alam, Logar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1249, 'Abdul Qadir', 'Male', DATE '1957-01-09', '0709890831', 'Kabul City, Kabul', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1250, 'Marzia Noori', 'Female', DATE '1970-08-20', '0719898750', 'Nad Ali, Helmand', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1251, 'Zabihullah', 'Male', DATE '1983-03-03', '0729906669', 'Bamyan City, Bamyan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1252, 'Roya Ahmad', 'Female', DATE '1996-10-14', '0739914588', 'Aybak, Samangan', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1253, 'Nasir Ahmad', 'Male', DATE '2009-05-25', '0749922507', 'Aino Mina, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1254, 'Mohammad Nabi', 'Male', DATE '1948-12-08', '0759930426', 'Behsud, Nangarhar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1255, 'Mahjabin', 'Female', DATE '1961-07-19', '0769938345', 'Taloqan, Takhar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1256, 'Shahidullah', 'Male', DATE '1974-02-02', '0779946264', 'Gardez, Paktia', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1257, 'Laila Hamidi', 'Female', DATE '1987-09-13', '0789954183', 'Firozkoh, Ghor', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1258, 'Abdul Rahman', 'Male', DATE '2000-04-24', '0799962102', 'Deh Sabz, Kabul', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1259, 'Khalid Rahimi', 'Male', DATE '2013-11-07', '0709970021', 'Ghazni City, Ghazni', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1260, 'Farzana Waziri', 'Female', DATE '1952-06-18', '0719977940', 'Farah City, Farah', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1261, 'Wali Mohammad', 'Male', DATE '1965-01-01', '0729985859', 'Asadabad, Kunar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1262, 'Fatima Noori', 'Female', DATE '1978-08-12', '0739993778', 'Arghandab, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1263, 'Hekmatullah', 'Male', DATE '1991-03-23', '0740001697', 'Mazar-e-Sharif, Balkh', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1264, 'Noor Ahmad', 'Male', DATE '2004-10-06', '0750009616', 'Faizabad, Badakhshan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1265, 'Sakina Mohammadi', 'Female', DATE '2017-05-17', '0760017535', 'Qalat, Zabul', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1266, 'Abdul Rahman', 'Male', DATE '1956-12-28', '0770025454', 'Chaghcharan, Ghor', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1267, 'Palwasha', 'Female', DATE '1969-07-11', '0780033373', 'Herat City, Herat', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1268, 'Obaidullah', 'Male', DATE '1982-02-22', '0790041292', 'Andar, Ghazni', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1269, 'Wali Mohammad', 'Male', DATE '1995-09-05', '0700049211', 'Sheberghan, Jawzjan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1270, 'Khadija Ahmad', 'Female', DATE '2008-04-16', '0710057130', 'Mehtarlam, Laghman', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1271, 'Sardar Mohammad', 'Male', DATE '1947-11-27', '0720065049', 'Panjwai, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1272, 'Gulalai', 'Female', DATE '1960-06-10', '0730072968', 'Dawlatabad, Balkh', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1273, 'Ehsanullah', 'Male', DATE '1973-01-21', '0740080887', 'Charikar, Parwan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1274, 'Hamidullah Safi', 'Male', DATE '1986-08-04', '0750088806', 'Maimana, Faryab', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1275, 'Marzia Noori', 'Female', DATE '1999-03-15', '0760096725', 'Kandahar City, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1276, 'Rohullah', 'Male', DATE '2012-10-26', '0770104644', 'Injil, Herat', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1277, 'Roya Ahmad', 'Female', DATE '1951-05-09', '0780112563', 'Baghlan City, Baghlan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1278, 'Habib Rahman', 'Male', DATE '1964-12-20', '0790120482', 'Sar-e-Pul City, Sar-e-Pul', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1279, 'Ahmad Khan', 'Male', DATE '1977-07-03', '0700128401', 'Pul-e-Alam, Logar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1280, 'Mahjabin', 'Female', DATE '1990-02-14', '0710136320', 'Spin Boldak, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1281, 'Ehsanullah', 'Male', DATE '2003-09-25', '0720144239', 'Nad Ali, Helmand', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1282, 'Laila Hamidi', 'Female', DATE '2016-04-08', '0730152158', 'Bamyan City, Bamyan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1283, 'Jamaluddin', 'Male', DATE '1955-11-19', '0740160077', 'Aybak, Samangan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1284, 'Rohullah', 'Male', DATE '1968-06-02', '0750167996', 'Daman, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1285, 'Farzana Waziri', 'Female', DATE '1981-01-13', '0760175915', 'Behsud, Nangarhar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1286, 'Azizullah', 'Male', DATE '1994-08-24', '0770183834', 'Taloqan, Takhar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1287, 'Fatima Noori', 'Female', DATE '2007-03-07', '0780191753', 'Gardez, Paktia', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1288, 'Zabihullah', 'Male', DATE '1946-10-18', '0790199672', 'Tirin Kot, Uruzgan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1289, 'Sher Mohammad', 'Male', DATE '1959-05-01', '0700207591', 'Deh Sabz, Kabul', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1290, 'Sakina Mohammadi', 'Female', DATE '1972-12-12', '0710215510', 'Ghazni City, Ghazni', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1291, 'Mohammad Nabi', 'Male', DATE '1985-07-23', '0720223429', 'Farah City, Farah', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1292, 'Palwasha', 'Female', DATE '1998-02-06', '0730231348', 'Mahmud Raqi, Kapisa', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1293, 'Abdul Basir', 'Male', DATE '2011-09-17', '0740239267', 'Arghandab, Kandahar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1294, 'Abdul Qadir', 'Male', DATE '1950-04-28', '0750247186', 'Mazar-e-Sharif, Balkh', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1295, 'Khadija Ahmad', 'Female', DATE '1963-11-11', '0760255105', 'Faizabad, Badakhshan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1296, 'Zabihullah', 'Male', DATE '1976-06-22', '0770263024', 'Khost City, Khost', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1297, 'Gulalai', 'Female', DATE '1989-01-05', '0780270943', 'Chaghcharan, Ghor', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1298, 'Nasir Ahmad', 'Male', DATE '2002-08-16', '0790278862', 'Herat City, Herat', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1299, 'Mohammad Nabi', 'Male', DATE '2015-03-27', '0700286781', 'Andar, Ghazni', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1300, 'Marzia Noori', 'Female', DATE '1954-10-10', '0710294700', 'Zaranj, Nimroz', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1301, 'Shahidullah', 'Male', DATE '1967-05-21', '0720302619', 'Mehtarlam, Laghman', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1302, 'Roya Ahmad', 'Female', DATE '1980-12-04', '0730310538', 'Panjwai, Kandahar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1303, 'Abdul Rahman', 'Male', DATE '1993-07-15', '0740318457', 'Dawlatabad, Balkh', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1304, 'Khalid Rahimi', 'Male', DATE '2006-02-26', '0750326376', 'Pul-e-Khumri, Baghlan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1305, 'Mahjabin', 'Female', DATE '1945-09-09', '0760334295', 'Maimana, Faryab', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1306, 'Wali Mohammad', 'Male', DATE '1958-04-20', '0770342214', 'Kandahar City, Kandahar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1307, 'Laila Hamidi', 'Female', DATE '1971-11-03', '0780350133', 'Injil, Herat', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1308, 'Hekmatullah', 'Male', DATE '1984-06-14', '0790358052', 'Kunduz City, Kunduz', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1309, 'Noor Ahmad', 'Male', DATE '1997-01-25', '0700365971', 'Sar-e-Pul City, Sar-e-Pul', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1310, 'Farzana Waziri', 'Female', DATE '2010-08-08', '0710373890', 'Pul-e-Alam, Logar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1311, 'Abdul Rahman', 'Male', DATE '1949-03-19', '0720381809', 'Spin Boldak, Kandahar', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1312, 'Fatima Noori', 'Female', DATE '1962-10-02', '0730389728', 'Lashkargah, Helmand', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1313, 'Obaidullah', 'Male', DATE '1975-05-13', '0740397647', 'Bamyan City, Bamyan', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1314, 'Wali Mohammad', 'Male', DATE '1988-12-24', '0750405566', 'Aybak, Samangan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1315, 'Sakina Mohammadi', 'Female', DATE '2001-07-07', '0760413485', 'Daman, Kandahar', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1316, 'Sardar Mohammad', 'Male', DATE '2014-02-18', '0770421404', 'Jalalabad, Nangarhar', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1317, 'Palwasha', 'Female', DATE '1953-09-01', '0780429323', 'Taloqan, Takhar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1318, 'Ehsanullah', 'Male', DATE '1966-04-12', '0790437242', 'Gardez, Paktia', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1319, 'Hamidullah Safi', 'Male', DATE '1979-11-23', '0700445161', 'Tirin Kot, Uruzgan', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1320, 'Khadija Ahmad', 'Female', DATE '1992-06-06', '0710453080', 'Kabul City, Kabul', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1321, 'Rohullah', 'Male', DATE '2005-01-17', '0720460999', 'Ghazni City, Ghazni', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1322, 'Gulalai', 'Female', DATE '2018-08-28', '0730468918', 'Farah City, Farah', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1323, 'Habib Rahman', 'Male', DATE '1957-03-11', '0740476837', 'Mahmud Raqi, Kapisa', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1324, 'Ahmad Khan', 'Male', DATE '1970-10-22', '0750484756', 'Aino Mina, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1325, 'Marzia Noori', 'Female', DATE '1983-05-05', '0760492675', 'Mazar-e-Sharif, Balkh', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1326, 'Ehsanullah', 'Male', DATE '1996-12-16', '0770500594', 'Faizabad, Badakhshan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1327, 'Roya Ahmad', 'Female', DATE '2009-07-27', '0780508513', 'Khost City, Khost', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1328, 'Jamaluddin', 'Male', DATE '1948-02-10', '0790516432', 'Firozkoh, Ghor', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1329, 'Rohullah', 'Male', DATE '1961-09-21', '0700524351', 'Herat City, Herat', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1330, 'Mahjabin', 'Female', DATE '1974-04-04', '0710532270', 'Andar, Ghazni', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1331, 'Azizullah', 'Male', DATE '1987-11-15', '0720540189', 'Zaranj, Nimroz', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1332, 'Laila Hamidi', 'Female', DATE '2000-06-26', '0730548108', 'Asadabad, Kunar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1333, 'Zabihullah', 'Male', DATE '2013-01-09', '0740556027', 'Panjwai, Kandahar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1334, 'Sher Mohammad', 'Male', DATE '1952-08-20', '0750563946', 'Dawlatabad, Balkh', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1335, 'Farzana Waziri', 'Female', DATE '1965-03-03', '0760571865', 'Pul-e-Khumri, Baghlan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1336, 'Mohammad Nabi', 'Male', DATE '1978-10-14', '0770579784', 'Qalat, Zabul', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1337, 'Fatima Noori', 'Female', DATE '1991-05-25', '0780587703', 'Kandahar City, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1338, 'Abdul Basir', 'Male', DATE '2004-12-08', '0790595622', 'Injil, Herat', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1339, 'Abdul Qadir', 'Male', DATE '2017-07-19', '0700603541', 'Kunduz City, Kunduz', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1340, 'Sakina Mohammadi', 'Female', DATE '1956-02-02', '0710611460', 'Sheberghan, Jawzjan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1341, 'Zabihullah', 'Male', DATE '1969-09-13', '0720619379', 'Pul-e-Alam, Logar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1342, 'Palwasha', 'Female', DATE '1982-04-24', '0730627298', 'Spin Boldak, Kandahar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1343, 'Nasir Ahmad', 'Male', DATE '1995-11-07', '0740635217', 'Lashkargah, Helmand', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1344, 'Mohammad Nabi', 'Male', DATE '2008-06-18', '0750643136', 'Charikar, Parwan', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1345, 'Khadija Ahmad', 'Female', DATE '1947-01-01', '0760651055', 'Aybak, Samangan', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1346, 'Shahidullah', 'Male', DATE '1960-08-12', '0770658974', 'Daman, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1347, 'Gulalai', 'Female', DATE '1973-03-23', '0780666893', 'Jalalabad, Nangarhar', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1348, 'Abdul Rahman', 'Male', DATE '1986-10-06', '0790674812', 'Baghlan City, Baghlan', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1349, 'Khalid Rahimi', 'Male', DATE '1999-05-17', '0700682731', 'Gardez, Paktia', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1350, 'Marzia Noori', 'Female', DATE '2012-12-28', '0710690650', 'Tirin Kot, Uruzgan', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1351, 'Wali Mohammad', 'Male', DATE '1951-07-11', '0720698569', 'Kabul City, Kabul', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1352, 'Roya Ahmad', 'Female', DATE '1964-02-22', '0730706488', 'Nad Ali, Helmand', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1353, 'Hekmatullah', 'Male', DATE '1977-09-05', '0740714407', 'Farah City, Farah', 'A-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1354, 'Noor Ahmad', 'Male', DATE '1990-04-16', '0750722326', 'Mahmud Raqi, Kapisa', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1355, 'Mahjabin', 'Female', DATE '2003-11-27', '0760730245', 'Aino Mina, Kandahar', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1356, 'Abdul Rahman', 'Male', DATE '2016-06-10', '0770738164', 'Behsud, Nangarhar', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1357, 'Laila Hamidi', 'Female', DATE '1955-01-21', '0780746083', 'Faizabad, Badakhshan', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1358, 'Obaidullah', 'Male', DATE '1968-08-04', '0790754002', 'Khost City, Khost', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1359, 'Wali Mohammad', 'Male', DATE '1981-03-15', '0700761921', 'Firozkoh, Ghor', 'AB+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1360, 'Farzana Waziri', 'Female', DATE '1994-10-26', '0710769840', 'Deh Sabz, Kabul', 'O-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1361, 'Sardar Mohammad', 'Male', DATE '2007-05-09', '0720777759', 'Andar, Ghazni', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1362, 'Fatima Noori', 'Female', DATE '1946-12-20', '0730785678', 'Zaranj, Nimroz', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1363, 'Ehsanullah', 'Male', DATE '1959-07-03', '0740793597', 'Asadabad, Kunar', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1364, 'Hamidullah Safi', 'Male', DATE '1972-02-14', '0750801516', 'Arghandab, Kandahar', 'B-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1365, 'Sakina Mohammadi', 'Female', DATE '1985-09-25', '0760809435', 'Dawlatabad, Balkh', 'O+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1366, 'Rohullah', 'Male', DATE '1998-04-08', '0770817354', 'Pul-e-Khumri, Baghlan', 'B+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1367, 'Palwasha', 'Female', DATE '2011-11-19', '0780825273', 'Qalat, Zabul', 'AB-');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1368, 'Habib Rahman', 'Male', DATE '1950-06-02', '0790833192', 'Chaghcharan, Ghor', 'A+');

INSERT INTO Patient
    (Patient_ID, Full_Name, Gender, Date_of_Birth,
     Phone_Number, Address, Blood_Group)
VALUES
    (1369, 'Ahmad Khan', 'Male', DATE '1963-01-13', '0700841111', 'Injil, Herat', 'B-');

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2001, 'Dr. Ahmad Wali', 'Cardiologist',
     '0711234567', 'ahmad.wali@hospital.com', 1);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2002, 'Dr. Farid Rahimi', 'Emergency Medicine',
     '0712345678', 'farid.rahimi@hospital.com', 2);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2003, 'Dr. Laila Hamidi', 'Pediatrician',
     '0713456789', 'laila.hamidi@hospital.com', 3);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2004, 'Dr. Abdul Basir', 'General Surgeon',
     '0714567890', 'abdul.basir@hospital.com', 4);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2005, 'Dr. Nasir Ahmad', 'Internal Medicine',
     '0715678901', 'nasir.ahmad@hospital.com', 5);


-- Additional doctors: 4 rows (total Doctor rows: 9)
INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2006, 'Dr. Mohammad Sadiq', 'Neurologist', '0716000006', 'm.sadiq@hospital.com', 1);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2007, 'Dr. Shafiqa Ahmad', 'Gynecologist', '0716000007', 'shafiqa.ahmad@hospital.com', 3);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2008, 'Dr. Abdul Hadi', 'Orthopedic Surgeon', '0716000008', 'abdul.hadi@hospital.com', 4);

INSERT INTO Doctor
    (Doctor_ID, Doctor_Name, Specialization,
     Phone_Number, Email, Department_ID)
VALUES
    (2009, 'Dr. Wahidullah', 'Dermatologist', '0716000009', 'wahidullah@hospital.com', 5);

INSERT INTO Users
    (User_ID, Username, Password, Role, Doctor_ID)
VALUES
    (3001, 'admin01', 'Admin123', 'Admin', NULL);

INSERT INTO Users
    (User_ID, Username, Password, Role, Doctor_ID)
VALUES
    (3002, 'reception01', 'Reception123', 'Receptionist', NULL);

INSERT INTO Users
    (User_ID, Username, Password, Role, Doctor_ID)
VALUES
    (3003, 'doctor01', 'Doctor123', 'Doctor', 2001);

INSERT INTO Users
    (User_ID, Username, Password, Role, Doctor_ID)
VALUES
    (3004, 'reception02', 'Reception456', 'Receptionist', NULL);


INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4001, 'Paracetamol 500mg', 500, 2.50,
     DATE '2027-08-15');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4002, 'Amoxicillin 500mg', 300, 8.00,
     DATE '2027-05-20');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4003, 'Omeprazole 20mg', 400, 4.50,
     DATE '2027-11-10');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4004, 'Ibuprofen 400mg', 350, 3.50,
     DATE '2027-09-25');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4005, 'Azithromycin 500mg', 200, 12.00,
     DATE '2027-04-18');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4006, 'Cetirizine 10mg', 250, 3.00,
     DATE '2028-01-12');-- Additional medicines: 64 rows (total Medicine rows: 70)
INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4007, 'Paracetamol 250mg', 100, 1.25, DATE '2027-01-01');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4008, 'Amoxicillin 300mg', 137, 2.55, DATE '2028-06-10');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4009, 'Omeprazole 350mg', 174, 3.85, DATE '2029-11-19');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4010, 'Ibuprofen 400mg', 211, 5.15, DATE '2027-04-28');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4011, 'Azithromycin 450mg', 248, 6.45, DATE '2028-09-09');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4012, 'Cetirizine 250mg', 285, 7.75, DATE '2029-02-18');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4013, 'Metformin 300mg', 322, 9.05, DATE '2027-07-27');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4014, 'Amlodipine 350mg', 359, 10.35, DATE '2028-12-08');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4015, 'Losartan 400mg', 396, 11.65, DATE '2029-05-17');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4016, 'Atorvastatin 450mg', 433, 12.95, DATE '2027-10-26');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4017, 'Ciprofloxacin 250mg', 470, 14.25, DATE '2028-03-07');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4018, 'Cefixime 300mg', 507, 15.55, DATE '2029-08-16');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4019, 'ORS Sachets 350mg', 544, 16.85, DATE '2027-01-25');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4020, 'Vitamin C 400mg', 581, 18.15, DATE '2028-06-06');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4021, 'Vitamin D3 450mg', 618, 19.45, DATE '2029-11-15');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4022, 'Salbutamol 250mg', 655, 20.75, DATE '2027-04-24');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4023, 'Diclofenac 300mg', 692, 22.05, DATE '2028-09-05');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4024, 'Loratadine 350mg', 729, 23.35, DATE '2029-02-14');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4025, 'Pantoprazole 400mg', 766, 24.65, DATE '2027-07-23');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4026, 'Iron Tablets 450mg', 803, 25.95, DATE '2028-12-04');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4027, 'Paracetamol 250mg', 840, 27.25, DATE '2029-05-13');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4028, 'Amoxicillin 300mg', 877, 28.55, DATE '2027-10-22');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4029, 'Omeprazole 350mg', 914, 29.85, DATE '2028-03-03');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4030, 'Ibuprofen 400mg', 951, 31.15, DATE '2029-08-12');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4031, 'Azithromycin 450mg', 988, 32.45, DATE '2027-01-21');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4032, 'Cetirizine 250mg', 124, 33.75, DATE '2028-06-02');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4033, 'Metformin 300mg', 161, 35.05, DATE '2029-11-11');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4034, 'Amlodipine 350mg', 198, 36.35, DATE '2027-04-20');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4035, 'Losartan 400mg', 235, 37.65, DATE '2028-09-01');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4036, 'Atorvastatin 450mg', 272, 38.95, DATE '2029-02-10');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4037, 'Ciprofloxacin 250mg', 309, 40.25, DATE '2027-07-19');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4038, 'Cefixime 300mg', 346, 41.55, DATE '2028-12-28');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4039, 'ORS Sachets 350mg', 383, 42.85, DATE '2029-05-09');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4040, 'Vitamin C 400mg', 420, 44.15, DATE '2027-10-18');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4041, 'Vitamin D3 450mg', 457, 45.45, DATE '2028-03-27');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4042, 'Salbutamol 250mg', 494, 46.75, DATE '2029-08-08');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4043, 'Diclofenac 300mg', 531, 48.05, DATE '2027-01-17');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4044, 'Loratadine 350mg', 568, 49.35, DATE '2028-06-26');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4045, 'Pantoprazole 400mg', 605, 50.65, DATE '2029-11-07');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4046, 'Iron Tablets 450mg', 642, 1.95, DATE '2027-04-16');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4047, 'Paracetamol 250mg', 679, 3.25, DATE '2028-09-25');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4048, 'Amoxicillin 300mg', 716, 4.55, DATE '2029-02-06');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4049, 'Omeprazole 350mg', 753, 5.85, DATE '2027-07-15');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4050, 'Ibuprofen 400mg', 790, 7.15, DATE '2028-12-24');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4051, 'Azithromycin 450mg', 827, 8.45, DATE '2029-05-05');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4052, 'Cetirizine 250mg', 864, 9.75, DATE '2027-10-14');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4053, 'Metformin 300mg', 901, 11.05, DATE '2028-03-23');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4054, 'Amlodipine 350mg', 938, 12.35, DATE '2029-08-04');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4055, 'Losartan 400mg', 975, 13.65, DATE '2027-01-13');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4056, 'Atorvastatin 450mg', 111, 14.95, DATE '2028-06-22');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4057, 'Ciprofloxacin 250mg', 148, 16.25, DATE '2029-11-03');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4058, 'Cefixime 300mg', 185, 17.55, DATE '2027-04-12');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4059, 'ORS Sachets 350mg', 222, 18.85, DATE '2028-09-21');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4060, 'Vitamin C 400mg', 259, 20.15, DATE '2029-02-02');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4061, 'Vitamin D3 450mg', 296, 21.45, DATE '2027-07-11');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4062, 'Salbutamol 250mg', 333, 22.75, DATE '2028-12-20');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4063, 'Diclofenac 300mg', 370, 24.05, DATE '2029-05-01');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4064, 'Loratadine 350mg', 407, 25.35, DATE '2027-10-10');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4065, 'Pantoprazole 400mg', 444, 26.65, DATE '2028-03-19');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4066, 'Iron Tablets 450mg', 481, 27.95, DATE '2029-08-28');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4067, 'Paracetamol 250mg', 518, 29.25, DATE '2027-01-09');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4068, 'Amoxicillin 300mg', 555, 30.55, DATE '2028-06-18');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4069, 'Omeprazole 350mg', 592, 31.85, DATE '2029-11-27');

INSERT INTO Medicine
    (Medicine_ID, Medicine_Name, Quantity, Unit_Price, Expiry_Date)
VALUES
    (4070, 'Ibuprofen 400mg', 629, 33.15, DATE '2027-04-08');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5001, 1001, 2001,
     DATE '2026-10-06', '09:00 AM', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5002, 1002, 2003,
     DATE '2026-10-06', '09:30 AM', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5003, 1003, 2005,
     DATE '2026-10-07', '10:00 AM', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5004, 1004, 2004,
     DATE '2026-10-07', '11:00 AM', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5005, 1005, 2002,
     DATE '2026-10-08', '02:00 PM', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5006, 1006, 2001,
     DATE '2026-10-08', '03:00 PM', 'Cancelled');-- Additional appointments: 194 rows (total Appointment rows: 200)
INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5007, 1009, 2001, DATE '2026-09-01', '08:00', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5008, 1010, 2002, DATE '2026-09-02', '09:07', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5009, 1011, 2003, DATE '2026-09-03', '10:14', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5010, 1012, 2004, DATE '2026-09-04', '11:21', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5011, 1013, 2005, DATE '2026-09-05', '12:28', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5012, 1014, 2006, DATE '2026-09-06', '13:35', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5013, 1015, 2007, DATE '2026-09-07', '14:42', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5014, 1016, 2008, DATE '2026-09-08', '15:49', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5015, 1017, 2009, DATE '2026-09-09', '16:56', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5016, 1018, 2001, DATE '2026-09-10', '17:03', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5017, 1019, 2002, DATE '2026-09-11', '08:10', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5018, 1020, 2003, DATE '2026-09-12', '09:17', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5019, 1021, 2004, DATE '2026-09-13', '10:24', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5020, 1022, 2005, DATE '2026-09-14', '11:31', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5021, 1023, 2006, DATE '2026-09-15', '12:38', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5022, 1024, 2007, DATE '2026-09-16', '13:45', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5023, 1025, 2008, DATE '2026-09-17', '14:52', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5024, 1026, 2009, DATE '2026-09-18', '15:59', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5025, 1027, 2001, DATE '2026-09-19', '16:06', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5026, 1028, 2002, DATE '2026-09-20', '17:13', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5027, 1029, 2003, DATE '2026-09-21', '08:20', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5028, 1030, 2004, DATE '2026-09-22', '09:27', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5029, 1031, 2005, DATE '2026-09-23', '10:34', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5030, 1032, 2006, DATE '2026-09-24', '11:41', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5031, 1033, 2007, DATE '2026-09-25', '12:48', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5032, 1034, 2008, DATE '2026-09-26', '13:55', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5033, 1035, 2009, DATE '2026-09-27', '14:02', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5034, 1036, 2001, DATE '2026-09-28', '15:09', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5035, 1037, 2002, DATE '2026-09-01', '16:16', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5036, 1038, 2003, DATE '2026-09-02', '17:23', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5037, 1039, 2004, DATE '2026-10-03', '08:30', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5038, 1040, 2005, DATE '2026-10-04', '09:37', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5039, 1041, 2006, DATE '2026-10-05', '10:44', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5040, 1042, 2007, DATE '2026-10-06', '11:51', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5041, 1043, 2008, DATE '2026-10-07', '12:58', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5042, 1044, 2009, DATE '2026-10-08', '13:05', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5043, 1045, 2001, DATE '2026-10-09', '14:12', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5044, 1046, 2002, DATE '2026-10-10', '15:19', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5045, 1047, 2003, DATE '2026-10-11', '16:26', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5046, 1048, 2004, DATE '2026-10-12', '17:33', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5047, 1049, 2005, DATE '2026-10-13', '08:40', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5048, 1050, 2006, DATE '2026-10-14', '09:47', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5049, 1051, 2007, DATE '2026-10-15', '10:54', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5050, 1052, 2008, DATE '2026-10-16', '11:01', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5051, 1053, 2009, DATE '2026-10-17', '12:08', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5052, 1054, 2001, DATE '2026-10-18', '13:15', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5053, 1055, 2002, DATE '2026-10-19', '14:22', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5054, 1056, 2003, DATE '2026-10-20', '15:29', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5055, 1057, 2004, DATE '2026-10-21', '16:36', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5056, 1058, 2005, DATE '2026-10-22', '17:43', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5057, 1059, 2006, DATE '2026-10-23', '08:50', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5058, 1060, 2007, DATE '2026-10-24', '09:57', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5059, 1061, 2008, DATE '2026-10-25', '10:04', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5060, 1062, 2009, DATE '2026-10-26', '11:11', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5061, 1063, 2001, DATE '2026-10-27', '12:18', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5062, 1064, 2002, DATE '2026-10-28', '13:25', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5063, 1065, 2003, DATE '2026-10-01', '14:32', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5064, 1066, 2004, DATE '2026-10-02', '15:39', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5065, 1067, 2005, DATE '2026-10-03', '16:46', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5066, 1068, 2006, DATE '2026-10-04', '17:53', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5067, 1069, 2007, DATE '2026-11-05', '08:00', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5068, 1070, 2008, DATE '2026-11-06', '09:07', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5069, 1071, 2009, DATE '2026-11-07', '10:14', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5070, 1072, 2001, DATE '2026-11-08', '11:21', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5071, 1073, 2002, DATE '2026-11-09', '12:28', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5072, 1074, 2003, DATE '2026-11-10', '13:35', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5073, 1075, 2004, DATE '2026-11-11', '14:42', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5074, 1076, 2005, DATE '2026-11-12', '15:49', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5075, 1077, 2006, DATE '2026-11-13', '16:56', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5076, 1078, 2007, DATE '2026-11-14', '17:03', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5077, 1079, 2008, DATE '2026-11-15', '08:10', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5078, 1080, 2009, DATE '2026-11-16', '09:17', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5079, 1081, 2001, DATE '2026-11-17', '10:24', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5080, 1082, 2002, DATE '2026-11-18', '11:31', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5081, 1083, 2003, DATE '2026-11-19', '12:38', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5082, 1084, 2004, DATE '2026-11-20', '13:45', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5083, 1085, 2005, DATE '2026-11-21', '14:52', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5084, 1086, 2006, DATE '2026-11-22', '15:59', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5085, 1087, 2007, DATE '2026-11-23', '16:06', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5086, 1088, 2008, DATE '2026-11-24', '17:13', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5087, 1089, 2009, DATE '2026-11-25', '08:20', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5088, 1090, 2001, DATE '2026-11-26', '09:27', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5089, 1091, 2002, DATE '2026-11-27', '10:34', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5090, 1092, 2003, DATE '2026-11-28', '11:41', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5091, 1093, 2004, DATE '2026-11-01', '12:48', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5092, 1094, 2005, DATE '2026-11-02', '13:55', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5093, 1095, 2006, DATE '2026-11-03', '14:02', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5094, 1096, 2007, DATE '2026-11-04', '15:09', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5095, 1097, 2008, DATE '2026-11-05', '16:16', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5096, 1098, 2009, DATE '2026-11-06', '17:23', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5097, 1099, 2001, DATE '2026-12-07', '08:30', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5098, 1100, 2002, DATE '2026-12-08', '09:37', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5099, 1101, 2003, DATE '2026-12-09', '10:44', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5100, 1102, 2004, DATE '2026-12-10', '11:51', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5101, 1103, 2005, DATE '2026-12-11', '12:58', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5102, 1104, 2006, DATE '2026-12-12', '13:05', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5103, 1105, 2007, DATE '2026-12-13', '14:12', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5104, 1106, 2008, DATE '2026-12-14', '15:19', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5105, 1107, 2009, DATE '2026-12-15', '16:26', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5106, 1108, 2001, DATE '2026-12-16', '17:33', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5107, 1109, 2002, DATE '2026-12-17', '08:40', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5108, 1110, 2003, DATE '2026-12-18', '09:47', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5109, 1111, 2004, DATE '2026-12-19', '10:54', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5110, 1112, 2005, DATE '2026-12-20', '11:01', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5111, 1113, 2006, DATE '2026-12-21', '12:08', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5112, 1114, 2007, DATE '2026-12-22', '13:15', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5113, 1115, 2008, DATE '2026-12-23', '14:22', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5114, 1116, 2009, DATE '2026-12-24', '15:29', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5115, 1117, 2001, DATE '2026-12-25', '16:36', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5116, 1118, 2002, DATE '2026-12-26', '17:43', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5117, 1119, 2003, DATE '2026-12-27', '08:50', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5118, 1120, 2004, DATE '2026-12-28', '09:57', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5119, 1121, 2005, DATE '2026-12-01', '10:04', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5120, 1122, 2006, DATE '2026-12-02', '11:11', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5121, 1123, 2007, DATE '2026-12-03', '12:18', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5122, 1124, 2008, DATE '2026-12-04', '13:25', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5123, 1125, 2009, DATE '2026-12-05', '14:32', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5124, 1126, 2001, DATE '2026-12-06', '15:39', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5125, 1127, 2002, DATE '2026-12-07', '16:46', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5126, 1128, 2003, DATE '2026-12-08', '17:53', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5127, 1129, 2004, DATE '2026-09-09', '08:00', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5128, 1130, 2005, DATE '2026-09-10', '09:07', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5129, 1131, 2006, DATE '2026-09-11', '10:14', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5130, 1132, 2007, DATE '2026-09-12', '11:21', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5131, 1133, 2008, DATE '2026-09-13', '12:28', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5132, 1134, 2009, DATE '2026-09-14', '13:35', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5133, 1135, 2001, DATE '2026-09-15', '14:42', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5134, 1136, 2002, DATE '2026-09-16', '15:49', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5135, 1137, 2003, DATE '2026-09-17', '16:56', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5136, 1138, 2004, DATE '2026-09-18', '17:03', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5137, 1139, 2005, DATE '2026-09-19', '08:10', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5138, 1140, 2006, DATE '2026-09-20', '09:17', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5139, 1141, 2007, DATE '2026-09-21', '10:24', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5140, 1142, 2008, DATE '2026-09-22', '11:31', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5141, 1143, 2009, DATE '2026-09-23', '12:38', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5142, 1144, 2001, DATE '2026-09-24', '13:45', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5143, 1145, 2002, DATE '2026-09-25', '14:52', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5144, 1146, 2003, DATE '2026-09-26', '15:59', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5145, 1147, 2004, DATE '2026-09-27', '16:06', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5146, 1148, 2005, DATE '2026-09-28', '17:13', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5147, 1149, 2006, DATE '2026-09-01', '08:20', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5148, 1150, 2007, DATE '2026-09-02', '09:27', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5149, 1151, 2008, DATE '2026-09-03', '10:34', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5150, 1152, 2009, DATE '2026-09-04', '11:41', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5151, 1153, 2001, DATE '2026-09-05', '12:48', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5152, 1154, 2002, DATE '2026-09-06', '13:55', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5153, 1155, 2003, DATE '2026-09-07', '14:02', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5154, 1156, 2004, DATE '2026-09-08', '15:09', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5155, 1157, 2005, DATE '2026-09-09', '16:16', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5156, 1158, 2006, DATE '2026-09-10', '17:23', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5157, 1159, 2007, DATE '2026-10-11', '08:30', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5158, 1160, 2008, DATE '2026-10-12', '09:37', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5159, 1161, 2009, DATE '2026-10-13', '10:44', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5160, 1162, 2001, DATE '2026-10-14', '11:51', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5161, 1163, 2002, DATE '2026-10-15', '12:58', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5162, 1164, 2003, DATE '2026-10-16', '13:05', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5163, 1165, 2004, DATE '2026-10-17', '14:12', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5164, 1166, 2005, DATE '2026-10-18', '15:19', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5165, 1167, 2006, DATE '2026-10-19', '16:26', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5166, 1168, 2007, DATE '2026-10-20', '17:33', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5167, 1169, 2008, DATE '2026-10-21', '08:40', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5168, 1170, 2009, DATE '2026-10-22', '09:47', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5169, 1171, 2001, DATE '2026-10-23', '10:54', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5170, 1172, 2002, DATE '2026-10-24', '11:01', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5171, 1173, 2003, DATE '2026-10-25', '12:08', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5172, 1174, 2004, DATE '2026-10-26', '13:15', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5173, 1175, 2005, DATE '2026-10-27', '14:22', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5174, 1176, 2006, DATE '2026-10-28', '15:29', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5175, 1177, 2007, DATE '2026-10-01', '16:36', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5176, 1178, 2008, DATE '2026-10-02', '17:43', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5177, 1179, 2009, DATE '2026-10-03', '08:50', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5178, 1180, 2001, DATE '2026-10-04', '09:57', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5179, 1181, 2002, DATE '2026-10-05', '10:04', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5180, 1182, 2003, DATE '2026-10-06', '11:11', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5181, 1183, 2004, DATE '2026-10-07', '12:18', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5182, 1184, 2005, DATE '2026-10-08', '13:25', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5183, 1185, 2006, DATE '2026-10-09', '14:32', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5184, 1186, 2007, DATE '2026-10-10', '15:39', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5185, 1187, 2008, DATE '2026-10-11', '16:46', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5186, 1188, 2009, DATE '2026-10-12', '17:53', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5187, 1189, 2001, DATE '2026-11-13', '08:00', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5188, 1190, 2002, DATE '2026-11-14', '09:07', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5189, 1191, 2003, DATE '2026-11-15', '10:14', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5190, 1192, 2004, DATE '2026-11-16', '11:21', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5191, 1193, 2005, DATE '2026-11-17', '12:28', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5192, 1194, 2006, DATE '2026-11-18', '13:35', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5193, 1195, 2007, DATE '2026-11-19', '14:42', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5194, 1196, 2008, DATE '2026-11-20', '15:49', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5195, 1197, 2009, DATE '2026-11-21', '16:56', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5196, 1198, 2001, DATE '2026-11-22', '17:03', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5197, 1199, 2002, DATE '2026-11-23', '08:10', 'Completed');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5198, 1200, 2003, DATE '2026-11-24', '09:17', 'Cancelled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5199, 1201, 2004, DATE '2026-11-25', '10:24', 'Scheduled');

INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID,
     Appointment_Date, Appointment_Time, Status)
VALUES
    (5200, 1202, 2005, DATE '2026-11-26', '11:31', 'Completed');

INSERT INTO Prescription
    (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date)
VALUES
    (6001, 1001, 2001, DATE '2026-10-06');

INSERT INTO Prescription
    (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date)
VALUES
    (6002, 1002, 2003, DATE '2026-10-06');

INSERT INTO Prescription
    (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date)
VALUES
    (6003, 1003, 2005, DATE '2026-10-07');

INSERT INTO Prescription
    (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date)
VALUES
    (6004, 1004, 2004, DATE '2026-10-07');

INSERT INTO Prescription
    (Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date)
VALUES
    (6005, 1005, 2002, DATE '2026-10-08');INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4003);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4004);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6002, 4001);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6002, 4006);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6003, 4003);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6003, 4002);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6004, 4004);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6005, 4001);-- Additional prescription-medicine links: 52 rows (total: 60)
INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4001);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4002);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4005);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4006);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4007);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4008);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4009);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4010);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4011);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4012);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4013);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4014);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4015);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4016);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4017);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4018);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4019);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4020);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4021);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4022);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4023);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4024);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4025);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4026);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4027);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4028);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4029);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4030);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4031);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4032);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4033);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4034);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4035);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4036);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4037);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4038);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4039);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4040);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4041);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4042);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4043);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4044);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4045);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4046);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4047);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4048);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4049);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4050);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4051);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4052);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4053);

INSERT INTO Prescription_Medicine
    (Prescription_ID, Medicine_ID)
VALUES
    (6001, 4054);

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7001, 1001, 1500,
     DATE '2026-10-06', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7002, 1002, 1200,
     DATE '2026-10-06', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7003, 1003, 800,
     DATE '2026-10-07', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7004, 1004, 2500,
     DATE '2026-10-07', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7005, 1005, 1000,
     DATE '2026-10-08', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7006, 1006, 1800,
     DATE '2026-10-08', 'Card', 'Paid');-- Additional payments: 124 rows (total Payment rows: 130)
INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7007, 1009, 250, DATE '2026-09-01', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7008, 1010, 423, DATE '2026-09-02', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7009, 1011, 596, DATE '2026-09-03', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7010, 1012, 769, DATE '2026-09-04', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7011, 1013, 942, DATE '2026-09-05', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7012, 1014, 1115, DATE '2026-09-06', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7013, 1015, 1288, DATE '2026-09-07', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7014, 1016, 1461, DATE '2026-09-08', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7015, 1017, 1634, DATE '2026-09-09', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7016, 1018, 1807, DATE '2026-09-10', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7017, 1019, 1980, DATE '2026-09-11', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7018, 1020, 2153, DATE '2026-09-12', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7019, 1021, 2326, DATE '2026-09-13', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7020, 1022, 2499, DATE '2026-09-14', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7021, 1023, 2672, DATE '2026-09-15', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7022, 1024, 2845, DATE '2026-09-16', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7023, 1025, 3018, DATE '2026-09-17', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7024, 1026, 3191, DATE '2026-09-18', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7025, 1027, 3364, DATE '2026-09-19', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7026, 1028, 3537, DATE '2026-09-20', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7027, 1029, 3710, DATE '2026-09-21', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7028, 1030, 3883, DATE '2026-09-22', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7029, 1031, 4056, DATE '2026-09-23', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7030, 1032, 4229, DATE '2026-09-24', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7031, 1033, 4402, DATE '2026-09-25', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7032, 1034, 4575, DATE '2026-09-26', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7033, 1035, 4748, DATE '2026-09-27', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7034, 1036, 4921, DATE '2026-09-28', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7035, 1037, 5094, DATE '2026-09-01', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7036, 1038, 5267, DATE '2026-09-02', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7037, 1039, 5440, DATE '2026-09-03', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7038, 1040, 5613, DATE '2026-10-04', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7039, 1041, 5786, DATE '2026-10-05', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7040, 1042, 5959, DATE '2026-10-06', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7041, 1043, 6132, DATE '2026-10-07', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7042, 1044, 6305, DATE '2026-10-08', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7043, 1045, 6478, DATE '2026-10-09', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7044, 1046, 6651, DATE '2026-10-10', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7045, 1047, 6824, DATE '2026-10-11', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7046, 1048, 6997, DATE '2026-10-12', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7047, 1049, 7170, DATE '2026-10-13', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7048, 1050, 7343, DATE '2026-10-14', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7049, 1051, 7516, DATE '2026-10-15', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7050, 1052, 7689, DATE '2026-10-16', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7051, 1053, 7862, DATE '2026-10-17', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7052, 1054, 8035, DATE '2026-10-18', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7053, 1055, 8208, DATE '2026-10-19', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7054, 1056, 8381, DATE '2026-10-20', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7055, 1057, 8554, DATE '2026-10-21', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7056, 1058, 8727, DATE '2026-10-22', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7057, 1059, 8900, DATE '2026-10-23', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7058, 1060, 9073, DATE '2026-10-24', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7059, 1061, 9246, DATE '2026-10-25', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7060, 1062, 9419, DATE '2026-10-26', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7061, 1063, 9592, DATE '2026-10-27', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7062, 1064, 9765, DATE '2026-10-28', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7063, 1065, 9938, DATE '2026-10-01', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7064, 1066, 360, DATE '2026-10-02', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7065, 1067, 533, DATE '2026-10-03', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7066, 1068, 706, DATE '2026-10-04', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7067, 1069, 879, DATE '2026-10-05', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7068, 1070, 1052, DATE '2026-10-06', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7069, 1071, 1225, DATE '2026-11-07', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7070, 1072, 1398, DATE '2026-11-08', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7071, 1073, 1571, DATE '2026-11-09', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7072, 1074, 1744, DATE '2026-11-10', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7073, 1075, 1917, DATE '2026-11-11', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7074, 1076, 2090, DATE '2026-11-12', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7075, 1077, 2263, DATE '2026-11-13', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7076, 1078, 2436, DATE '2026-11-14', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7077, 1079, 2609, DATE '2026-11-15', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7078, 1080, 2782, DATE '2026-11-16', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7079, 1081, 2955, DATE '2026-11-17', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7080, 1082, 3128, DATE '2026-11-18', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7081, 1083, 3301, DATE '2026-11-19', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7082, 1084, 3474, DATE '2026-11-20', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7083, 1085, 3647, DATE '2026-11-21', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7084, 1086, 3820, DATE '2026-11-22', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7085, 1087, 3993, DATE '2026-11-23', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7086, 1088, 4166, DATE '2026-11-24', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7087, 1089, 4339, DATE '2026-11-25', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7088, 1090, 4512, DATE '2026-11-26', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7089, 1091, 4685, DATE '2026-11-27', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7090, 1092, 4858, DATE '2026-11-28', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7091, 1093, 5031, DATE '2026-11-01', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7092, 1094, 5204, DATE '2026-11-02', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7093, 1095, 5377, DATE '2026-11-03', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7094, 1096, 5550, DATE '2026-11-04', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7095, 1097, 5723, DATE '2026-11-05', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7096, 1098, 5896, DATE '2026-11-06', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7097, 1099, 6069, DATE '2026-11-07', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7098, 1100, 6242, DATE '2026-11-08', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7099, 1101, 6415, DATE '2026-11-09', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7100, 1102, 6588, DATE '2026-12-10', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7101, 1103, 6761, DATE '2026-12-11', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7102, 1104, 6934, DATE '2026-12-12', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7103, 1105, 7107, DATE '2026-12-13', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7104, 1106, 7280, DATE '2026-12-14', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7105, 1107, 7453, DATE '2026-12-15', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7106, 1108, 7626, DATE '2026-12-16', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7107, 1109, 7799, DATE '2026-12-17', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7108, 1110, 7972, DATE '2026-12-18', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7109, 1111, 8145, DATE '2026-12-19', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7110, 1112, 8318, DATE '2026-12-20', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7111, 1113, 8491, DATE '2026-12-21', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7112, 1114, 8664, DATE '2026-12-22', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7113, 1115, 8837, DATE '2026-12-23', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7114, 1116, 9010, DATE '2026-12-24', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7115, 1117, 9183, DATE '2026-12-25', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7116, 1118, 9356, DATE '2026-12-26', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7117, 1119, 9529, DATE '2026-12-27', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7118, 1120, 9702, DATE '2026-12-28', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7119, 1121, 9875, DATE '2026-12-01', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7120, 1122, 297, DATE '2026-12-02', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7121, 1123, 470, DATE '2026-12-03', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7122, 1124, 643, DATE '2026-12-04', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7123, 1125, 816, DATE '2026-12-05', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7124, 1126, 989, DATE '2026-12-06', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7125, 1127, 1162, DATE '2026-12-07', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7126, 1128, 1335, DATE '2026-12-08', 'Card', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7127, 1129, 1508, DATE '2026-12-09', 'Cash', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7128, 1130, 1681, DATE '2026-12-10', 'Card', 'Paid');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7129, 1131, 1854, DATE '2026-12-11', 'Cash', 'Pending');

INSERT INTO Payment
    (Payment_ID, Patient_ID, Amount,
     Payment_Date, Payment_Method, Payment_Status)
VALUES
    (7130, 1132, 2027, DATE '2026-12-12', 'Card', 'Pending');

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8001, 'Staff Salaries',
     'Monthly staff salaries', 85000,
     DATE '2026-10-01', 'Bank Transfer', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8002, 'Medicine Purchases',
     'Purchase of medicines for pharmacy', 45000,
     DATE '2026-10-02', 'Bank Transfer', 'Paid', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8003, 'Medical Supplies',
     'Surgical and medical supplies', 30000,
     DATE '2026-10-03', 'Cash', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8004, 'Electricity',
     'Monthly electricity bill', 12500,
     DATE '2026-10-04', 'Bank Transfer', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8005, 'Water',
     'Monthly water expense', 3500,
     DATE '2026-10-05', 'Cash', 'Paid', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8006, 'Internet and Telephone',
     'Monthly internet and telephone', 5000,
     DATE '2026-10-06', 'Card', 'Paid', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8007, 'Cleaning Services',
     'Hospital cleaning service', 7500,
     DATE '2026-10-07', 'Cash', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8008, 'Office Supplies',
     'Paper, pens and office materials', 4200,
     DATE '2026-10-08', 'Cash', 'Paid', 3004);
INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8009, 'Equipment Maintenance',
     'Maintenance of hospital equipment', 15000,
     DATE '2026-10-09', 'Card', 'Pending', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8010, 'Security Services',
     'Monthly security service', 10000,
     DATE '2026-10-10', 'Bank Transfer', 'Paid', 3001);



-- Additional expenses: 40 rows (total Expense rows: 50)
INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8011, 'Staff Salaries', 'Hospital staff salaries expense', 1000, DATE '2026-09-01', 'Cash', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8012, 'Medicine Purchases', 'Hospital medicine purchases expense', 2873, DATE '2026-09-02', 'Card', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8013, 'Medical Supplies', 'Hospital medical supplies expense', 4746, DATE '2026-09-03', 'Bank Transfer', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8014, 'Electricity', 'Hospital electricity expense', 6619, DATE '2026-09-04', 'Cash', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8015, 'Water', 'Hospital water expense', 8492, DATE '2026-09-05', 'Card', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8016, 'Internet and Telephone', 'Hospital internet and telephone expense', 10365, DATE '2026-09-06', 'Bank Transfer', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8017, 'Cleaning Services', 'Hospital cleaning services expense', 12238, DATE '2026-09-07', 'Cash', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8018, 'Office Supplies', 'Hospital office supplies expense', 14111, DATE '2026-09-08', 'Card', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8019, 'Equipment Maintenance', 'Hospital equipment maintenance expense', 15984, DATE '2026-09-09', 'Bank Transfer', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8020, 'Security Services', 'Hospital security services expense', 17857, DATE '2026-09-10', 'Cash', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8021, 'Building Maintenance', 'Hospital building maintenance expense', 19730, DATE '2026-10-11', 'Card', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8022, 'Laboratory Supplies', 'Hospital laboratory supplies expense', 21603, DATE '2026-10-12', 'Bank Transfer', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8023, 'Patient Food', 'Hospital patient food expense', 23476, DATE '2026-10-13', 'Cash', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8024, 'Transport', 'Hospital transport expense', 25349, DATE '2026-10-14', 'Card', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8025, 'Waste Management', 'Hospital waste management expense', 27222, DATE '2026-10-15', 'Bank Transfer', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8026, 'Staff Salaries', 'Hospital staff salaries expense', 29095, DATE '2026-10-16', 'Cash', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8027, 'Medicine Purchases', 'Hospital medicine purchases expense', 30968, DATE '2026-10-17', 'Card', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8028, 'Medical Supplies', 'Hospital medical supplies expense', 32841, DATE '2026-10-18', 'Bank Transfer', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8029, 'Electricity', 'Hospital electricity expense', 34714, DATE '2026-10-19', 'Cash', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8030, 'Water', 'Hospital water expense', 36587, DATE '2026-10-20', 'Card', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8031, 'Internet and Telephone', 'Hospital internet and telephone expense', 38460, DATE '2026-11-21', 'Bank Transfer', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8032, 'Cleaning Services', 'Hospital cleaning services expense', 40333, DATE '2026-11-22', 'Cash', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8033, 'Office Supplies', 'Hospital office supplies expense', 42206, DATE '2026-11-23', 'Card', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8034, 'Equipment Maintenance', 'Hospital equipment maintenance expense', 44079, DATE '2026-11-24', 'Bank Transfer', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8035, 'Security Services', 'Hospital security services expense', 45952, DATE '2026-11-25', 'Cash', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8036, 'Building Maintenance', 'Hospital building maintenance expense', 47825, DATE '2026-11-26', 'Card', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8037, 'Laboratory Supplies', 'Hospital laboratory supplies expense', 49698, DATE '2026-11-27', 'Bank Transfer', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8038, 'Patient Food', 'Hospital patient food expense', 2570, DATE '2026-11-28', 'Cash', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8039, 'Transport', 'Hospital transport expense', 4443, DATE '2026-11-01', 'Card', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8040, 'Waste Management', 'Hospital waste management expense', 6316, DATE '2026-11-02', 'Bank Transfer', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8041, 'Staff Salaries', 'Hospital staff salaries expense', 8189, DATE '2026-12-03', 'Cash', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8042, 'Medicine Purchases', 'Hospital medicine purchases expense', 10062, DATE '2026-12-04', 'Card', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8043, 'Medical Supplies', 'Hospital medical supplies expense', 11935, DATE '2026-12-05', 'Bank Transfer', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8044, 'Electricity', 'Hospital electricity expense', 13808, DATE '2026-12-06', 'Cash', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8045, 'Water', 'Hospital water expense', 15681, DATE '2026-12-07', 'Card', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8046, 'Internet and Telephone', 'Hospital internet and telephone expense', 17554, DATE '2026-12-08', 'Bank Transfer', 'Pending', 3004);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8047, 'Cleaning Services', 'Hospital cleaning services expense', 19427, DATE '2026-12-09', 'Cash', 'Paid', 3001);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8048, 'Office Supplies', 'Hospital office supplies expense', 21300, DATE '2026-12-10', 'Card', 'Pending', 3002);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8049, 'Equipment Maintenance', 'Hospital equipment maintenance expense', 23173, DATE '2026-12-11', 'Bank Transfer', 'Paid', 3003);

INSERT INTO Expense
    (Expense_ID, Expense_Category, Description, Amount,
     Expense_Date, Payment_Method, Payment_Status, User_ID)
VALUES
    (8050, 'Security Services', 'Hospital security services expense', 25046, DATE '2026-12-12', 'Cash', 'Pending', 3004);

ALTER TABLE Users ADD (
    Full_Name VARCHAR2(100),
    Email VARCHAR2(150)
);

ALTER TABLE Users ADD CONSTRAINT uq_users_email
UNIQUE (Email);



ALTER TABLE Prescription_Medicine ADD (
    Quantity NUMBER DEFAULT 1 NOT NULL,
    Instructions VARCHAR2(500)
);


commit;

select * from users;


SELECT USERNAME, ROLE
FROM USERS;

select * from users;


SELECT COUNT(DISTINCT PATIENT_ID) AS TOTAL_PATIENTS
FROM PRESCRIPTION
WHERE DOCTOR_ID = (
    SELECT DOCTOR_ID
    FROM DOCTOR
    WHERE UPPER(DOCTOR_NAME) = UPPER('Dr. Ahmad Wali Khan')
);