CREATE DATABASE IF NOT EXISTS college_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE college_management;

CREATE TABLE IF NOT EXISTS departments (
 id INT AUTO_INCREMENT PRIMARY KEY,
 department_code VARCHAR(12) NOT NULL UNIQUE,
 department_name VARCHAR(100) NOT NULL UNIQUE,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
 id INT AUTO_INCREMENT PRIMARY KEY,
 username VARCHAR(50) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 role ENUM('Admin','Staff') NOT NULL DEFAULT 'Staff',
 is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS students (
 id INT AUTO_INCREMENT PRIMARY KEY,
 student_code VARCHAR(25) NOT NULL UNIQUE,
 full_name VARCHAR(120) NOT NULL,
 email VARCHAR(120) UNIQUE,
 phone VARCHAR(20),
 gender ENUM('Female','Male','Other') NULL,
 date_of_birth DATE NULL,
 admission_date DATE NOT NULL,
 department_id INT NOT NULL,
 semester TINYINT UNSIGNED NOT NULL,
 gpa DECIMAL(3,2) NOT NULL DEFAULT 0.00,
 status ENUM('Active','Graduated','Suspended') NOT NULL DEFAULT 'Active',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_student_department FOREIGN KEY(department_id) REFERENCES departments(id),
 CONSTRAINT chk_student_semester CHECK(semester BETWEEN 1 AND 12),
 CONSTRAINT chk_student_gpa CHECK(gpa BETWEEN 0 AND 4)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS teachers (
 id INT AUTO_INCREMENT PRIMARY KEY,
 employee_code VARCHAR(25) NOT NULL UNIQUE,
 full_name VARCHAR(120) NOT NULL,
 email VARCHAR(120) UNIQUE,
 phone VARCHAR(20),
 department_id INT NOT NULL,
 hire_date DATE NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_teacher_department FOREIGN KEY(department_id) REFERENCES departments(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS courses (
 id INT AUTO_INCREMENT PRIMARY KEY,
 course_code VARCHAR(20) NOT NULL UNIQUE,
 course_name VARCHAR(120) NOT NULL,
 department_id INT NOT NULL,
 credits TINYINT UNSIGNED NOT NULL,
 capacity SMALLINT UNSIGNED NOT NULL DEFAULT 60,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_course_department FOREIGN KEY(department_id) REFERENCES departments(id),
 CONSTRAINT chk_course_credits CHECK(credits BETWEEN 1 AND 10),
 CONSTRAINT chk_course_capacity CHECK(capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS course_offerings (
 id INT AUTO_INCREMENT PRIMARY KEY,
 course_id INT NOT NULL,
 teacher_id INT NULL,
 academic_year VARCHAR(9) NOT NULL,
 semester_name ENUM('Spring','Summer','Fall','Winter') NOT NULL,
 section_code VARCHAR(10) NOT NULL DEFAULT 'A',
 CONSTRAINT fk_offering_course FOREIGN KEY(course_id) REFERENCES courses(id),
 CONSTRAINT fk_offering_teacher FOREIGN KEY(teacher_id) REFERENCES teachers(id) ON DELETE SET NULL,
 UNIQUE KEY uq_offering(course_id, academic_year, semester_name, section_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS enrollments (
 id INT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 offering_id INT NOT NULL,
 enrolled_on DATE NOT NULL,
 enrollment_status ENUM('Enrolled','Completed','Dropped') NOT NULL DEFAULT 'Enrolled',
 UNIQUE KEY uq_student_offering(student_id, offering_id),
 CONSTRAINT fk_enrollment_student FOREIGN KEY(student_id) REFERENCES students(id),
 CONSTRAINT fk_enrollment_offering FOREIGN KEY(offering_id) REFERENCES course_offerings(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS attendance (
 id BIGINT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 course_id INT NOT NULL,
 attendance_date DATE NOT NULL,
 status ENUM('Present','Absent','Late') NOT NULL,
 marked_by INT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_attendance(student_id, course_id, attendance_date),
 CONSTRAINT fk_attendance_student FOREIGN KEY(student_id) REFERENCES students(id),
 CONSTRAINT fk_attendance_course FOREIGN KEY(course_id) REFERENCES courses(id),
 CONSTRAINT fk_attendance_user FOREIGN KEY(marked_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS examinations (
 id INT AUTO_INCREMENT PRIMARY KEY,
 course_id INT NOT NULL,
 exam_name VARCHAR(100) NOT NULL,
 exam_date DATE NOT NULL,
 max_marks DECIMAL(6,2) NOT NULL,
 CONSTRAINT fk_exam_course FOREIGN KEY(course_id) REFERENCES courses(id),
 CONSTRAINT chk_exam_max CHECK(max_marks > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS marks (
 id INT AUTO_INCREMENT PRIMARY KEY,
 examination_id INT NOT NULL,
 student_id INT NOT NULL,
 marks_obtained DECIMAL(6,2) NOT NULL,
 grade VARCHAR(3),
 UNIQUE KEY uq_exam_student(examination_id, student_id),
 CONSTRAINT fk_marks_exam FOREIGN KEY(examination_id) REFERENCES examinations(id),
 CONSTRAINT fk_marks_student FOREIGN KEY(student_id) REFERENCES students(id),
 CONSTRAINT chk_marks_nonnegative CHECK(marks_obtained >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fee_records (
 id INT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 academic_year VARCHAR(9) NOT NULL,
 fee_type ENUM('Tuition','Library','Laboratory','Transport','Other') NOT NULL,
 amount_due DECIMAL(10,2) NOT NULL,
 amount_paid DECIMAL(10,2) NOT NULL DEFAULT 0,
 due_date DATE NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_fee_student FOREIGN KEY(student_id) REFERENCES students(id),
 CONSTRAINT chk_fee_due CHECK(amount_due >= 0),
 CONSTRAINT chk_fee_paid CHECK(amount_paid >= 0 AND amount_paid <= amount_due)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
 id BIGINT AUTO_INCREMENT PRIMARY KEY,
 fee_record_id INT NOT NULL,
 amount DECIMAL(10,2) NOT NULL,
 payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 payment_method ENUM('Cash','Card','UPI','Bank Transfer') NOT NULL,
 reference_no VARCHAR(60) UNIQUE,
 CONSTRAINT fk_payment_fee FOREIGN KEY(fee_record_id) REFERENCES fee_records(id),
 CONSTRAINT chk_payment_amount CHECK(amount > 0)
) ENGINE=InnoDB;

CREATE INDEX idx_students_department ON students(department_id);
CREATE INDEX idx_attendance_date ON attendance(attendance_date);
CREATE INDEX idx_fee_due_date ON fee_records(due_date);

-- Views: reusable read-only reporting queries.
CREATE OR REPLACE VIEW v_department_summary AS
SELECT d.id, d.department_name,
       COUNT(DISTINCT s.id) AS student_count,
       COUNT(DISTINCT c.id) AS course_count,
       ROUND(AVG(s.gpa),2) AS average_gpa
FROM departments d
LEFT JOIN students s ON s.department_id=d.id
LEFT JOIN courses c ON c.department_id=d.id
GROUP BY d.id, d.department_name;

CREATE OR REPLACE VIEW v_student_attendance_summary AS
SELECT s.id AS student_id, s.full_name,
       COUNT(a.id) AS total_classes,
       SUM(CASE WHEN a.status IN ('Present','Late') THEN 1 ELSE 0 END) AS present_count,
       COALESCE(ROUND(100.0 * SUM(CASE WHEN a.status IN ('Present','Late') THEN 1 ELSE 0 END)
          / NULLIF(COUNT(a.id),0),2),0) AS attendance_percentage
FROM students s LEFT JOIN attendance a ON a.student_id=s.id
GROUP BY s.id, s.full_name;

CREATE OR REPLACE VIEW v_fee_balance AS
SELECT f.id, s.student_code, s.full_name, f.fee_type, f.academic_year,
       f.amount_due, f.amount_paid, (f.amount_due-f.amount_paid) AS balance,
       f.due_date
FROM fee_records f JOIN students s ON s.id=f.student_id;

-- Trigger: do not allow marks above the examination maximum.
DROP TRIGGER IF EXISTS trg_marks_validate_insert;
DELIMITER //
CREATE TRIGGER trg_marks_validate_insert BEFORE INSERT ON marks
FOR EACH ROW
BEGIN
 DECLARE v_max DECIMAL(6,2);
 SELECT max_marks INTO v_max FROM examinations WHERE id=NEW.examination_id;
 IF NEW.marks_obtained > v_max THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks cannot exceed maximum marks';
 END IF;
END//
DELIMITER ;

DROP TRIGGER IF EXISTS trg_marks_validate_update;
DELIMITER //
CREATE TRIGGER trg_marks_validate_update BEFORE UPDATE ON marks
FOR EACH ROW
BEGIN
 DECLARE v_max DECIMAL(6,2);
 SELECT max_marks INTO v_max FROM examinations WHERE id=NEW.examination_id;
 IF NEW.marks_obtained > v_max THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks cannot exceed maximum marks';
 END IF;
END//
DELIMITER ;

-- Stored procedure: transaction-safe payment posting.
DROP PROCEDURE IF EXISTS sp_record_payment;
DELIMITER //
CREATE PROCEDURE sp_record_payment(
 IN p_fee_record_id INT, IN p_amount DECIMAL(10,2),
 IN p_method VARCHAR(30), IN p_reference VARCHAR(60)
)
BEGIN
 DECLARE v_due DECIMAL(10,2);
 DECLARE v_paid DECIMAL(10,2);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT amount_due, amount_paid INTO v_due, v_paid
 FROM fee_records WHERE id=p_fee_record_id FOR UPDATE;
 IF v_due IS NULL THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Fee record not found';
 END IF;
 IF p_amount <= 0 OR v_paid + p_amount > v_due THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment amount is invalid or exceeds balance';
 END IF;
 INSERT INTO payments(fee_record_id, amount, payment_method, reference_no)
 VALUES(p_fee_record_id, p_amount, p_method, p_reference);
 UPDATE fee_records SET amount_paid=amount_paid+p_amount WHERE id=p_fee_record_id;
 COMMIT;
END//
DELIMITER ;
