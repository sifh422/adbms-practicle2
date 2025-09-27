-- =====================================================
-- 1. CLEAN UP AND CREATE TABLE
-- =====================================================
DROP TABLE IF EXISTS StudentEnrollments;

CREATE TABLE StudentEnrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    enrollment_date DATE NOT NULL,
    semester VARCHAR(20) NOT NULL,
    version INT DEFAULT 1,
    UNIQUE KEY unique_enrollment (student_name, course_id, semester)
);

-- =====================================================
-- 2. INSERT INITIAL DATA
-- =====================================================
INSERT INTO StudentEnrollments (student_name, course_id, enrollment_date, semester) VALUES
('Aditya', 'CSE201', '2025-07-01', 'July-2025'),
('Neha', 'CSE202', '2025-07-01', 'July-2025'),
('Vikram', 'CSE201', '2025-07-01', 'July-2025');

SELECT 'Initial Data:' AS Status;
SELECT * FROM StudentEnrollments;

-- =====================================================
-- PART A: Prevent Duplicate Enrollments
-- =====================================================
-- User 1 tries to enroll Aditya in CSE201 again
INSERT IGNORE INTO StudentEnrollments (student_name, course_id, enrollment_date, semester) 
VALUES ('Aditya', 'CSE201', '2025-07-02', 'July-2025');

-- User 2 tries to enroll Aditya in CSE201 again  
INSERT IGNORE INTO StudentEnrollments (student_name, course_id, enrollment_date, semester) 
VALUES ('Aditya', 'CSE201', '2025-07-03', 'July-2025');

SELECT 'Part A - After Preventing Duplicates:' AS Status;
SELECT * FROM StudentEnrollments;

-- =====================================================
-- PART B: SELECT FOR UPDATE Demo (Transaction Locking)
-- =====================================================
START TRANSACTION;

SELECT * FROM StudentEnrollments 
WHERE student_name = 'Aditya' AND course_id = 'CSE201' AND semester='July-2025'
FOR UPDATE;

UPDATE StudentEnrollments 
SET enrollment_date = '2025-07-15', version = version + 1
WHERE student_name = 'Aditya' AND course_id = 'CSE201' AND semester='July-2025';

SELECT 'Part B - After Transaction Update:' AS Status;
SELECT * FROM StudentEnrollments 
WHERE student_name = 'Aditya' AND course_id = 'CSE201' AND semester='July-2025';

COMMIT;

-- =====================================================
-- PART C: Consistency with Versioning (Simulating Concurrency)
-- =====================================================
-- User 1 Transaction
START TRANSACTION;

SELECT * FROM StudentEnrollments 
WHERE student_name = 'Vikram' AND course_id = 'CSE201' AND semester='July-2025'
FOR UPDATE;

UPDATE StudentEnrollments 
SET enrollment_date = '2025-08-01', version = version + 1
WHERE student_name = 'Vikram' AND course_id = 'CSE201' AND semester='July-2025';

SELECT 'Part C - After User 1 Update:' AS Status;
SELECT * FROM StudentEnrollments 
WHERE student_name = 'Vikram' AND course_id = 'CSE201' AND semester='July-2025';

COMMIT;

-- User 2 Transaction
START TRANSACTION;

SELECT * FROM StudentEnrollments 
WHERE student_name = 'Vikram' AND course_id = 'CSE201' AND semester='July-2025'
FOR UPDATE;

UPDATE StudentEnrollments 
SET enrollment_date = '2025-08-15', version = version + 1
WHERE student_name = 'Vikram' AND course_id = 'CSE201' AND semester='July-2025';

SELECT 'Part C - After User 2 Update:' AS Status;
SELECT * FROM StudentEnrollments 
WHERE student_name = 'Vikram' AND course_id = 'CSE201' AND semester='July-2025';

COMMIT;

-- =====================================================
-- FINAL OUTPUT
-- =====================================================
SELECT 'Final Student Enrollments:' AS Status;
SELECT * FROM StudentEnrollments ORDER BY enrollment_id;
