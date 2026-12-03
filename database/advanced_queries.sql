USE college_management;

-- 1. Correlated subquery: students whose GPA is above their department average.
SELECT s.student_code, s.full_name, s.gpa, d.department_name
FROM students s
JOIN departments d ON d.id=s.department_id
WHERE s.gpa > (
  SELECT AVG(s2.gpa) FROM students s2
  WHERE s2.department_id=s.department_id
);

-- 2. Courses with zero enrollments in the selected academic year/term.
SELECT c.course_code, c.course_name
FROM courses c
WHERE NOT EXISTS (
  SELECT 1
  FROM course_offerings o
  JOIN enrollments e ON e.offering_id=o.id
  WHERE o.course_id=c.id
    AND o.academic_year='2026-2027'
    AND o.semester_name='Fall'
);

-- 3. CTE: departments whose average GPA exceeds 3.2 and have more than 20 students.
WITH department_stats AS (
  SELECT department_id, COUNT(*) AS student_count, AVG(gpa) AS average_gpa
  FROM students
  GROUP BY department_id
)
SELECT d.department_name, ds.student_count, ROUND(ds.average_gpa,2) AS average_gpa
FROM department_stats ds
JOIN departments d ON d.id=ds.department_id
WHERE ds.average_gpa > 3.2 AND ds.student_count > 20;

-- 4. Second-highest distinct GPA in each department.
WITH ranked_gpas AS (
  SELECT department_id, gpa,
         DENSE_RANK() OVER(PARTITION BY department_id ORDER BY gpa DESC) AS gpa_rank
  FROM students
)
SELECT d.department_name, rg.gpa AS second_highest_gpa
FROM ranked_gpas rg
JOIN departments d ON d.id=rg.department_id
WHERE rg.gpa_rank=2;

-- 5. Read from reporting views.
SELECT * FROM v_department_summary;
SELECT * FROM v_student_attendance_summary;
SELECT * FROM v_fee_balance;

-- 6. Transaction example: demonstrate rollback safely.
START TRANSACTION;
UPDATE students SET gpa=LEAST(gpa+0.01,4.00) WHERE student_code='STU-2026-001';
ROLLBACK; -- Undo the demonstration update.

-- 7. Stored procedure call example. Use a valid fee ID and amount <= balance.
-- CALL sp_record_payment(1, 500.00, 'UPI', 'DEMO-UPI-0001');
