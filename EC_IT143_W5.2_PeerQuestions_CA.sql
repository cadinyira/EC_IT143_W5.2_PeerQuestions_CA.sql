/*
File: EC_IT143_W5.2_PeerQuestions_CA.sql
Author: Charles Adinyira
Course: EC IT143 - Final Project 5.2
Date: <today>
Purpose: Answers to 2 peer-directed questions (Schools & Health).
Assumed peer table examples:
 - Teachers(teacher_id, teacher_name, grade_assigned, school_id, assignment_date)
 - Students(student_id, grade, school_id)
 - Appointments(appointment_id, clinic_id, appointment_date, status) -- status is 'attended'/'missed'
 - Clinics(clinic_id, clinic_name)
*/

/* ------------------------------------------------------------------
 Peer Question 1 (Schools)
 How has teacher allocation changed relative to student enrollment per grade?
-------------------------------------------------------------------*/
-- This example compares teacher counts per grade against student counts per grade by year.
;WITH teacher_alloc AS (
  SELECT
    grade_assigned AS grade,
    COUNT(DISTINCT teacher_id) AS teachers_assigned
  FROM dbo.Teachers
  GROUP BY grade_assigned
),
student_counts AS (
  SELECT
    grade,
    COUNT(student_id) AS students_enrolled
  FROM dbo.Students
  GROUP BY grade
)
SELECT
  COALESCE(t.grade, s.grade) AS grade,
  ISNULL(teachers_assigned,0) AS teachers_assigned,
  ISNULL(students_enrolled,0) AS students_enrolled,
  CASE 
    WHEN ISNULL(teachers_assigned,0) = 0 THEN NULL
    ELSE CAST(ISNULL(students_enrolled,0) AS FLOAT) / teachers_assigned
  END AS students_per_teacher
FROM teacher_alloc t
FULL OUTER JOIN student_counts s ON t.grade = s.grade
ORDER BY grade;

/* ------------------------------------------------------------------
 Peer Question 2 (Health)
 What percentage of appointments were missed per clinic last month?
-------------------------------------------------------------------*/
SELECT
  c.clinic_id,
  c.clinic_name,
  SUM(CASE WHEN a.status = 'missed' THEN 1 ELSE 0 END) AS missed_count,
  COUNT(a.appointment_id) AS total_appointments,
  CASE WHEN COUNT(a.appointment_id)=0 THEN 0
       ELSE CAST(SUM(CASE WHEN a.status = 'missed' THEN 1 ELSE 0 END) AS FLOAT) / COUNT(a.appointment_id) * 100
  END AS pct_missed
FROM dbo.Appointments a
JOIN dbo.Clinics c ON a.clinic_id = c.clinic_id
WHERE YEAR(a.appointment_date) = YEAR(GETDATE())
  AND MONTH(a.appointment_date) = MONTH(DATEADD(MONTH,-1,GETDATE()))  -- last month
GROUP BY c.clinic_id, c.clinic_name
ORDER BY pct_missed DESC;
