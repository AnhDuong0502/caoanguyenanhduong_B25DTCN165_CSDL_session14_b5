CREATE DATABASE rikkeiclinic_admission;
USE rikkeiclinic_admission;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL
);

CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

CREATE TABLE beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES employees(employee_id)
);

INSERT INTO patients VALUES
(1,'Nguyen Van An'),
(2,'Tran Thi Binh'),
(3,'Le Hoang Cuong');

INSERT INTO employees VALUES
(101,'Dr. Hoang Minh','Doctor'),
(102,'Dr. Lan Anh','Doctor');

INSERT INTO departments VALUES
(1,'Khoa Ngoai'),
(2,'Khoa Noi');

INSERT INTO beds VALUES
(101,1,NULL),
(102,1,NULL),
(201,2,NULL);
DELIMITER \\

CREATE PROCEDURE find_available_bed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN
    SELECT bed_id INTO p_bed_id
    FROM beds
    WHERE dept_id = p_dept_id AND patient_id IS NULL
    LIMIT 1;

    IF p_bed_id IS NULL THEN
        SET p_bed_id = 0;
    END IF;
END\\

DELIMITER ;
DELIMITER \\

CREATE PROCEDURE admit_patient(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_appointment_date DATETIME,
    IN p_dept_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_bed_id INT;
    DECLARE v_existing_bed INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'error: system failure';
    END;

    START TRANSACTION;

    SELECT bed_id INTO v_existing_bed
    FROM beds
    WHERE patient_id = p_patient_id
    LIMIT 1;

    IF v_existing_bed IS NOT NULL THEN
        ROLLBACK;
        SET p_message = 'denied: patient is already admitted';
    ELSE
        CALL find_available_bed(p_dept_id, v_bed_id);

        IF v_bed_id = 0 THEN
            ROLLBACK;
            SET p_message = 'denied: no available bed in department';
        ELSE
            INSERT INTO appointments(patient_id, doctor_id, appointment_date, status)
            VALUES (p_patient_id, p_doctor_id, p_appointment_date, 'Admitted');

            UPDATE beds
            SET patient_id = p_patient_id
            WHERE bed_id = v_bed_id;

            COMMIT;
            SET p_message = CONCAT('admitted successfully: bed ', v_bed_id);
        END IF;
    END IF;
END\\

DELIMITER ;
CALL admit_patient(1, 101, '2026-05-15 08:00:00', 1, @msg);
SELECT @msg;

CALL admit_patient(2, 102, '2026-05-15 09:00:00', 1, @msg);
SELECT @msg;

CALL admit_patient(1, 101, '2026-05-16 08:00:00', 2, @msg);
SELECT @msg;

CALL admit_patient(3, 102, '2026-05-16 10:00:00', 3, @msg);
SELECT @msg;