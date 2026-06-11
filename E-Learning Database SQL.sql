-- MySQL Database Design and Queries – E-Learning 
-- Create Database
CREATE DATABASE ElearningDB;
USE ElearningDB;

CREATE TABLE learners (
    learner_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    country VARCHAR(50)
);
INSERT INTO learners(learner_id,full_name,country) VALUES
(1, 'Aarav Kumar', 'India'),
(2, 'Sophia Lee', 'USA'),
(3, 'Rahul Sharma', 'India'),
(4, 'Emily Davis', 'UK'),
(5, 'Mohammed Ali', 'UAE');

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10,2)
);
INSERT INTO courses(course_id,Course_name,Category,Unit_price) VALUES
(101, 'Python for Beginners', 'Programming', 120.00),
(102, 'Advanced SQL', 'Database', 150.00),
(103, 'Power BI Dashboard', 'Analytics', 180.00),
(104, 'Digital Marketing Mastery', 'Marketing', 130.00),
(105, 'Excel for Data Analysis', 'Analytics', 100.00);

CREATE TABLE purchases (
    purchase_id INT PRIMARY KEY,
    learner_id INT,
    course_id INT,
    quantity INT,
    purchase_date DATE,

    FOREIGN KEY (learner_id) REFERENCES learners(learner_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO purchases (purchase_id, learner_id,Course_id,quantity,purchase_date) values
(1001, 1, 101, 1, '2026-05-01'),
(1002, 1, 102, 2, '2026-05-02'),
(1003, 2, 103, 1, '2026-05-03'),
(1004, 3, 101, 3, '2026-05-04'),
(1005, 3, 105, 1, '2026-05-05'),
(1006, 4, 104, 2, '2026-05-06'),
(1007, 5, 103, 1, '2026-05-07'),
(1008, 2, 105, 2, '2026-05-08');

-- 2. Data Exploration Using Joins
-- INNER JOIN
SELECT
    l.full_name AS learner_name,
    l.country,
    c.course_name,
    c.category,
    p.quantity,
    (p.quantity * c.unit_price, 2) AS total_amount,
    p.purchase_date
FROM purchases p
INNER JOIN learners l
    ON p.learner_id = l.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id


-- LEFT JOIN
SELECT
    l.full_name AS learner_name,
    c.course_name,
    c.category,
    p.quantity,
    (IFNULL(p.quantity * c.unit_price,0),2) AS total_amount,
    p.purchase_date
FROM learners l
LEFT JOIN purchases p
    ON l.learner_id = p.learner_id
LEFT JOIN courses c
    ON p.course_id = c.course_id;


-- RIGHT JOIN
SELECT
    l.full_name AS learner_name,
    c.course_name,
    c.category,
    p.quantity,
    FORMAT(IFNULL(p.quantity * c.unit_price,0),2) AS total_amount,
    p.purchase_date
FROM learners l
RIGHT JOIN purchases p
    ON l.learner_id = p.learner_id
RIGHT JOIN courses c
    ON p.course_id = c.course_id;


-- 3. Analytical Queries
-- Each learner’s total spending with country
SELECT
    l.full_name AS learner_name,
    l.country,
    FORMAT(SUM(p.quantity * c.unit_price), 2) AS total_spent
FROM learners l
INNER JOIN purchases p
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name, l.country
ORDER BY SUM(p.quantity * c.unit_price) DESC;

--  Category-wise total revenue and unique learners
SELECT
    c.category,
    (SUM(p.quantity * c.unit_price), 2) AS total_revenue,
    COUNT(DISTINCT p.learner_id) AS unique_learners
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY c.category
ORDER BY SUM(p.quantity * c.unit_price) DESC;

-- Q2. Top 3 most purchased courses
SELECT
    c.course_name,
    SUM(p.quantity) AS total_quantity_sold
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY c.course_id, c.course_name
ORDER BY total_quantity_sold DESC
LIMIT 3;


--  Learners who purchased from more than one category
SELECT
    l.full_name,
    COUNT(DISTINCT c.category) AS categories_purchased
FROM learners l
INNER JOIN purchases p
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name
HAVING COUNT(DISTINCT c.category) > 1;

--  Courses not purchased at all
SELECT
    c.course_name,
    c.category
FROM courses c
LEFT JOIN purchases p
    ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL;