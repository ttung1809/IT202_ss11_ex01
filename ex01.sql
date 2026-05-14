DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id   INT          AUTO_INCREMENT PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    phone        VARCHAR(20)  NOT NULL,
    email        VARCHAR(100),
    created_at   DATETIME     DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Doctors (
    doctor_id    INT          AUTO_INCREMENT PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    specialty    VARCHAR(100) NOT NULL
);

CREATE TABLE Appointments (
    appointment_id   INT          AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT          NOT NULL,
    doctor_id        INT          NOT NULL,
    appointment_date DATE         NOT NULL,
    status           VARCHAR(20)  NOT NULL DEFAULT 'Pending',
    note             VARCHAR(255),
    created_at       DATETIME     DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_patient FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    CONSTRAINT fk_doctor  FOREIGN KEY (doctor_id)  REFERENCES Doctors(doctor_id),
    CONSTRAINT chk_status CHECK (status IN ('Pending', 'Completed', 'Cancelled'))
);

INSERT INTO Patients (full_name, phone, email) VALUES
    ('Nguyễn Văn An',   '0901111111', 'an.nguyen@email.com'),
    ('Trần Thị Bình',   '0902222222', 'binh.tran@email.com'),
    ('Lê Hoàng Nam',    '0903333333', 'nam.le@email.com'),
    ('Phạm Thu Hà',     '0904444444', 'ha.pham@email.com'),
    ('Đỗ Minh Tuấn',    '0905555555', 'tuan.do@email.com');

INSERT INTO Doctors (full_name, specialty) VALUES
    ('BS. Nguyễn Thị Mai',   'Nội khoa'),
    ('BS. Trần Văn Hùng',    'Ngoại khoa'),
    ('BS. Lê Thị Lan',       'Da liễu');

INSERT INTO Appointments (patient_id, doctor_id, appointment_date, status, note) VALUES
    (1, 1, '2024-06-01', 'Pending',   'Khám định kỳ'),
    (2, 2, '2024-06-02', 'Pending',   'Đau bụng'),
    (3, 3, '2024-05-20', 'Completed', 'Đã khám xong'),
    (4, 1, '2024-05-18', 'Completed', 'Tái khám'),
    (5, 2, '2024-05-25', 'Cancelled', 'Bệnh nhân bận'),
    (1, 3, '2024-06-10', 'Pending',   'Khám da liễu');

DROP PROCEDURE IF EXISTS CancelAppointment;

DELIMITER //

CREATE PROCEDURE CancelAppointment(IN p_appointment_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);

    IF NOT EXISTS (
        SELECT 1 FROM Appointments
        WHERE appointment_id = p_appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Lịch khám không tồn tại.';
    END IF;

    SELECT status INTO v_status
    FROM Appointments
    WHERE appointment_id = p_appointment_id;

    IF v_status = 'Pending' THEN
        UPDATE Appointments
        SET status = 'Cancelled'
        WHERE appointment_id = p_appointment_id;

        SELECT CONCAT('Hủy lịch thành công! Appointment ID: ', p_appointment_id) AS result;

    ELSEIF v_status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Không thể hủy lịch đã hoàn tất (Completed).';

    ELSEIF v_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Lịch khám này đã được hủy trước đó.';

    ELSE
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Trạng thái lịch khám không hợp lệ.';
    END IF;

END //

DELIMITER ;

SELECT appointment_id, patient_id, status, note
FROM Appointments
ORDER BY appointment_id;

CALL CancelAppointment(1);
CALL CancelAppointment(2);
CALL CancelAppointment(3);
CALL CancelAppointment(5);
CALL CancelAppointment(999);

SELECT appointment_id, patient_id, status, note
FROM Appointments
ORDER BY appointment_id;