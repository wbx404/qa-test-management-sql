# QA Test Management Database

A small, self-contained SQL project that models the workflow of a software
testing (QA) team: **projects → test cases → test runs → defects**.

It is written for **SQLite** (no setup required) and is also compatible with
PostgreSQL / MySQL with minor type adjustments. The single script creates the
schema, loads sample data, and runs a set of example queries ranging from basic
`SELECT` statements to multi-table joins, aggregations, subqueries, and a view.

## Features

- Relational schema covering the core entities of a test-management system
- Sample data for 5 team members, 3 projects, 9 test cases, 11 test runs and 4 defects
- Example queries demonstrating `SELECT`, `WHERE`, `ORDER BY`, `JOIN`,
  `GROUP BY`, conditional aggregation, subqueries, `UPDATE`, `DELETE` and a `VIEW`
- Re-runnable: the script drops existing objects before recreating them

## Repository structure

```
.
├── qa_test_management.sql   # schema + sample data + example queries
└── README.md
```

## Data model

| Table | Description |
|-------|-------------|
| `team_members` | Testers, developers and leads |
| `projects` | Software products under test |
| `test_cases` | Test cases, typed as `Functional` or `Non-Functional` |
| `test_runs` | Each execution of a test case (`Pass` / `Fail` / `Blocked`) |
| `defects` | Bugs raised from failed runs, with severity and status (bug life cycle) |

Relationships:

```
projects 1───* test_cases 1───* test_runs 1───* defects
team_members 1───* test_cases   (created_by)
team_members 1───* test_runs    (executed_by)
team_members 1───* defects      (assigned_to)
```

## Requirements

- [SQLite 3](https://www.sqlite.org/) **or** any Python 3 install (ships with the
  `sqlite3` module — no extra dependencies)

## Usage

Using the SQLite CLI:

```bash
sqlite3 qa.db < qa_test_management.sql
```

Using Python only (no SQLite CLI needed):

```python
import sqlite3

con = sqlite3.connect("qa.db")
con.executescript(open("qa_test_management.sql").read())

for row in con.execute("SELECT * FROM v_test_report WHERE result = 'Fail'"):
    print(row)
```

## Example query and output

Pass rate per project (query `3.4` in the script):

| project | total_runs | passed | pass_rate_pct |
|---------|-----------|--------|---------------|
| Online Banking App | 6 | 4 | 66.7 |
| E-commerce Website | 5 | 2 | 40.0 |

## License

Released under the MIT License. Feel free to use it as a learning reference.
