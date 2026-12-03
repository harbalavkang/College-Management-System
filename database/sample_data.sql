USE college_management;
INSERT IGNORE INTO departments(department_code,department_name) VALUES
('CSE','Computer Science & Engineering'),('ECE','Electronics & Communication'),('BBA','Business Administration');

INSERT IGNORE INTO students(student_code,full_name,email,phone,gender,admission_date,department_id,semester,gpa,status)
SELECT 'STU-2026-001','Aarav Sharma','aarav@example.com','9876500001','Male','2026-07-01',id,3,3.65,'Active' FROM departments WHERE department_code='CSE';
INSERT IGNORE INTO students(student_code,full_name,email,phone,gender,admission_date,department_id,semester,gpa,status)
SELECT 'STU-2026-002','Meera Kaur','meera@example.com','9876500002','Female','2026-07-01',id,3,3.82,'Active' FROM departments WHERE department_code='CSE';
INSERT IGNORE INTO students(student_code,full_name,email,phone,gender,admission_date,department_id,semester,gpa,status)
SELECT 'STU-2026-003','Kabir Singh','kabir@example.com','9876500003','Male','2026-07-02',id,2,3.21,'Active' FROM departments WHERE department_code='ECE';

INSERT IGNORE INTO teachers(employee_code,full_name,email,phone,department_id,hire_date)
SELECT 'EMP-001','Dr. Nisha Verma','nisha@example.com','9811100001',id,'2022-06-01' FROM departments WHERE department_code='CSE';
INSERT IGNORE INTO teachers(employee_code,full_name,email,phone,department_id,hire_date)
SELECT 'EMP-002','Prof. Aman Gill','aman@example.com','9811100002',id,'2023-01-10' FROM departments WHERE department_code='ECE';

INSERT IGNORE INTO courses(course_code,course_name,department_id,credits,capacity)
SELECT 'CSE101','Database Management Systems',id,4,60 FROM departments WHERE department_code='CSE';
INSERT IGNORE INTO courses(course_code,course_name,department_id,credits,capacity)
SELECT 'CSE102','Data Structures',id,4,60 FROM departments WHERE department_code='CSE';
INSERT IGNORE INTO courses(course_code,course_name,department_id,credits,capacity)
SELECT 'ECE101','Digital Electronics',id,3,50 FROM departments WHERE department_code='ECE';

INSERT IGNORE INTO fee_records(student_id,academic_year,fee_type,amount_due,amount_paid,due_date)
SELECT id,'2026-2027','Tuition',45000,25000,'2027-01-15' FROM students WHERE student_code='STU-2026-001';
INSERT IGNORE INTO fee_records(student_id,academic_year,fee_type,amount_due,amount_paid,due_date)
SELECT id,'2026-2027','Library',2500,0,'2027-01-15' FROM students WHERE student_code='STU-2026-002';
