
-- Start clean so the script can be re-run any time.
DROP TABLE IF EXISTS defects;
DROP TABLE IF EXISTS test_runs;
DROP TABLE IF EXISTS test_cases;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS team_members;

-- People on the team (testers and developers)
CREATE TABLE team_members (
    member_id   INTEGER PRIMARY KEY,
    full_name   TEXT    NOT NULL,
    role        TEXT    NOT NULL CHECK (role IN ('Tester', 'Developer', 'Lead')),
    email       TEXT    NOT NULL UNIQUE
);

-- Software projects under test
CREATE TABLE projects (
    project_id  INTEGER PRIMARY KEY,
    name        TEXT    NOT NULL,
    start_date  DATE    NOT NULL,
    status      TEXT    NOT NULL CHECK (status IN ('Active', 'On Hold', 'Closed'))
);

-- Individual test cases belonging to a project
CREATE TABLE test_cases (
    test_case_id INTEGER PRIMARY KEY,
    project_id   INTEGER NOT NULL,
    title        TEXT    NOT NULL,
    -- The key distinction the job posting asks about:
    test_type    TEXT    NOT NULL CHECK (test_type IN ('Functional', 'Non-Functional')),
    priority     TEXT    NOT NULL CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),
    created_by   INTEGER NOT NULL,
    FOREIGN KEY (project_id) REFERENCES projects(project_id),
    FOREIGN KEY (created_by) REFERENCES team_members(member_id)
);

-- Each time a test case is executed = one test run
CREATE TABLE test_runs (
    run_id       INTEGER PRIMARY KEY,
    test_case_id INTEGER NOT NULL,
    executed_by  INTEGER NOT NULL,
    run_date     DATE    NOT NULL,
    result       TEXT    NOT NULL CHECK (result IN ('Pass', 'Fail', 'Blocked')),
    environment  TEXT    NOT NULL,  -- e.g. 'Chrome', 'iOS', 'Staging'
    FOREIGN KEY (test_case_id) REFERENCES test_cases(test_case_id),
    FOREIGN KEY (executed_by)  REFERENCES team_members(member_id)
);

-- A failed test run can raise a defect (the bug life cycle)
CREATE TABLE defects (
    defect_id    INTEGER PRIMARY KEY,
    run_id       INTEGER NOT NULL,
    title        TEXT    NOT NULL,
    severity     TEXT    NOT NULL CHECK (severity IN ('Minor', 'Major', 'Critical')),
    status       TEXT    NOT NULL CHECK (status IN ('Open', 'In Progress', 'Closed')),
    assigned_to  INTEGER,           -- usually a Developer; can be NULL if unassigned
    created_date DATE    NOT NULL,
    FOREIGN KEY (run_id)      REFERENCES test_runs(run_id),
    FOREIGN KEY (assigned_to) REFERENCES team_members(member_id)
);


-- 2. SAMPLE DATA  (INSERT)

INSERT INTO team_members (member_id, full_name, role, email) VALUES
    (1, 'Giulia Rossi',   'Tester',    'giulia.rossi@example.com'),
    (2, 'Marco Bianchi',  'Tester',    'marco.bianchi@example.com'),
    (3, 'Sofia Conti',    'Developer', 'sofia.conti@example.com'),
    (4, 'Luca Greco',     'Developer', 'luca.greco@example.com'),
    (5, 'Elena Ricci',    'Lead',      'elena.ricci@example.com');

INSERT INTO projects (project_id, name, start_date, status) VALUES
    (1, 'Online Banking App', '2026-01-15', 'Active'),
    (2, 'E-commerce Website', '2026-02-01', 'Active'),
    (3, 'Internal HR Portal',  '2025-09-10', 'Closed');

INSERT INTO test_cases (test_case_id, project_id, title, test_type, priority, created_by) VALUES
    (1, 1, 'User can log in with valid credentials',        'Functional',     'Critical', 1),
    (2, 1, 'Login fails with wrong password',               'Functional',     'High',     1),
    (3, 1, 'Money transfer updates balance correctly',      'Functional',     'Critical', 2),
    (4, 1, 'Login page loads within 2 seconds',             'Non-Functional', 'Medium',   1),
    (5, 2, 'Add product to shopping cart',                  'Functional',     'High',     2),
    (6, 2, 'Checkout with credit card',                     'Functional',     'Critical', 2),
    (7, 2, 'Homepage handles 1000 concurrent users',        'Non-Functional', 'High',     5),
    (8, 2, 'Search returns relevant results',               'Functional',     'Medium',   1),
    (9, 3, 'Employee can submit leave request',             'Functional',     'Low',      2);

INSERT INTO test_runs (run_id, test_case_id, executed_by, run_date, result, environment) VALUES
    (1,  1, 1, '2026-06-01', 'Pass',    'Chrome'),
    (2,  2, 1, '2026-06-01', 'Pass',    'Chrome'),
    (3,  3, 2, '2026-06-02', 'Fail',    'Chrome'),
    (4,  4, 1, '2026-06-02', 'Fail',    'Chrome'),
    (5,  5, 2, '2026-06-03', 'Pass',    'Firefox'),
    (6,  6, 2, '2026-06-03', 'Fail',    'Firefox'),
    (7,  7, 5, '2026-06-04', 'Blocked', 'Staging'),
    (8,  8, 1, '2026-06-04', 'Pass',    'Chrome'),
    (9,  1, 2, '2026-06-05', 'Pass',    'iOS'),
    (10, 3, 2, '2026-06-06', 'Pass',    'Chrome'),  -- re-test after fix
    (11, 6, 1, '2026-06-07', 'Fail',    'iOS');

INSERT INTO defects (defect_id, run_id, title, severity, status, assigned_to, created_date) VALUES
    (1, 3,  'Balance not updated after transfer',     'Critical', 'Closed',      3, '2026-06-02'),
    (2, 4,  'Login page takes 5s to load',            'Major',    'In Progress', 4, '2026-06-02'),
    (3, 6,  'Checkout crashes on Firefox',            'Critical', 'Open',        3, '2026-06-03'),
    (4, 11, 'Checkout button unresponsive on iOS',    'Major',    'Open',        NULL, '2026-06-07');



-- 3. QUERIES  (from simple to more advanced)


-- 3.1  Basic SELECT + WHERE + ORDER BY
--      All Critical-priority test cases, newest id first.
SELECT test_case_id, title, priority
FROM   test_cases
WHERE  priority = 'Critical'
ORDER  BY test_case_id DESC;

-- 3.2  Functional vs Non-Functional split (what the posting asks about)
--      Count test cases of each type.
SELECT test_type, COUNT(*) AS num_cases
FROM   test_cases
GROUP  BY test_type;

-- 3.3  JOIN: list every test run with its test-case title and who executed it.
SELECT r.run_id,
       tc.title           AS test_case,
       m.full_name        AS executed_by,
       r.result,
       r.run_date
FROM   test_runs   r
JOIN   test_cases  tc ON r.test_case_id = tc.test_case_id
JOIN   team_members m ON r.executed_by  = m.member_id
ORDER  BY r.run_date;

-- 3.4  Aggregation: pass rate per project.
--      Demonstrates JOIN + GROUP BY + conditional counting.
SELECT p.name AS project,
       COUNT(*)                                              AS total_runs,
       SUM(CASE WHEN r.result = 'Pass' THEN 1 ELSE 0 END)    AS passed,
       ROUND(
           100.0 * SUM(CASE WHEN r.result = 'Pass' THEN 1 ELSE 0 END) / COUNT(*),
           1
       )                                                     AS pass_rate_pct
FROM   test_runs  r
JOIN   test_cases tc ON r.test_case_id = tc.test_case_id
JOIN   projects   p  ON tc.project_id  = p.project_id
GROUP  BY p.name
ORDER  BY pass_rate_pct DESC;

-- 3.5  Open defects with their severity and the developer assigned.
--      LEFT JOIN so an unassigned defect still shows (assigned_to = NULL).
SELECT d.defect_id,
       d.title,
       d.severity,
       d.status,
       COALESCE(m.full_name, 'UNASSIGNED') AS assigned_to
FROM   defects d
LEFT   JOIN team_members m ON d.assigned_to = m.member_id
WHERE  d.status <> 'Closed'
ORDER  BY d.severity DESC;

-- 3.6  Subquery: which test cases have EVER failed at least once?
SELECT title
FROM   test_cases
WHERE  test_case_id IN (
           SELECT test_case_id
           FROM   test_runs
           WHERE  result = 'Fail'
       );

-- 3.7  Defect count per developer (only people who have defects assigned).
SELECT m.full_name                AS developer,
       COUNT(d.defect_id)         AS defects_assigned
FROM   team_members m
JOIN   defects d ON d.assigned_to = m.member_id
GROUP  BY m.full_name
ORDER  BY defects_assigned DESC;



-- 4. UPDATE & DELETE  (data modification)


-- 4.1  UPDATE: a developer fixed defect #3, so move it to 'In Progress'.
UPDATE defects
SET    status = 'In Progress'
WHERE  defect_id = 3;

-- 4.2  Assign the unassigned defect (#4) to a developer.
UPDATE defects
SET    assigned_to = 4
WHERE  defect_id = 4;

-- 4.3  DELETE: remove an obsolete test case (HR portal project is Closed).
--      (Delete its child rows first to respect foreign keys.)
DELETE FROM test_runs  WHERE test_case_id = 9;
DELETE FROM test_cases WHERE test_case_id = 9;


-- 5. VIEW  (a reusable saved query - nice bonus to show)

-- A "test execution report" the QA lead could open any time.
DROP VIEW IF EXISTS v_test_report;
CREATE VIEW v_test_report AS
SELECT p.name        AS project,
       tc.title      AS test_case,
       tc.test_type,
       r.result,
       r.run_date,
       m.full_name   AS tester
FROM   test_runs   r
JOIN   test_cases  tc ON r.test_case_id = tc.test_case_id
JOIN   projects    p  ON tc.project_id  = p.project_id
JOIN   team_members m ON r.executed_by  = m.member_id;

-- Use the view like a normal table:
SELECT * FROM v_test_report WHERE result = 'Fail';
