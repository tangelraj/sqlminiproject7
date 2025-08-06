-- 1. Departments Table
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL
);

-- 2. Doctors Table
CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(100) NOT NULL,
    department_id INT,
    specialization VARCHAR(100),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- 3. Patients Table (Personal Info only)
CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10),
    date_of_birth DATE,
    phone_number VARCHAR(15)
);

-- 4. Appointments Table (Visit Records)
CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    diagnosis TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

-- 5. Medications Table (Prescribed Meds per Visit)
CREATE TABLE medications (
    medication_id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT,
    medication_name VARCHAR(100),
    dosage VARCHAR(50),
    duration VARCHAR(50),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);
CREATE INDEX idx_appointment_date ON appointments(appointment_date);
CREATE INDEX idx_patient_id ON appointments(patient_id);
CREATE INDEX idx_doctor_id ON appointments(doctor_id);
EXPLAIN
SELECT a.appointment_date, d.doctor_name, a.diagnosis
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.patient_id = 101
ORDER BY a.appointment_date DESC;
SELECT patient_id, full_name, visit_count
FROM (
    SELECT p.patient_id, p.full_name, COUNT(a.appointment_id) AS visit_count
    FROM patients p
    JOIN appointments a ON p.patient_id = a.patient_id
    GROUP BY p.patient_id
) AS visit_summary
WHERE visit_count = (
    SELECT MAX(visit_total) 
    FROM (
        SELECT COUNT(*) AS visit_total 
        FROM appointments 
        GROUP BY patient_id
    ) AS max_visits
);
CREATE VIEW patient_visit_dashboard AS
SELECT
    a.appointment_id,
    p.full_name AS patient_name,
    d.doctor_name,
    dep.department_name,
    a.appointment_date,
    a.diagnosis
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN departments dep ON d.department_id = dep.department_id;
SELECT appointment_date, diagnosis
FROM appointments
WHERE patient_id = 101
ORDER BY appointment_date DESC
LIMIT 5;
INSERT INTO departments (department_name) VALUES ('Cardiology'), ('Neurology');

INSERT INTO doctors (doctor_name, department_id, specialization)
VALUES ('Dr. Arjun Mehta', 1, 'Cardiologist'), ('Dr. Priya Nair', 2, 'Neurologist');

INSERT INTO patients (full_name, gender, date_of_birth, phone_number)
VALUES ('Ravi Kumar', 'Male', '1985-03-12', '9876543210');

INSERT INTO appointments (patient_id, doctor_id, appointment_date, diagnosis)
VALUES (1, 1, '2025-08-05 10:00:00', 'High BP'), (1, 2, '2025-08-06 11:30:00', 'Migraine');

INSERT INTO medications (appointment_id, medication_name, dosage, duration)
VALUES (1, 'Amlodipine', '5mg', '30 days');
