# CampusCore — College Management System (RDBMS)

A locally deployable college administration web app built with **Flask + MySQL 8**. It includes a responsive frontend, Python backend, normalized relational schema, sample records, views, indexes, constraints, triggers, a transaction-safe stored procedure, and a practical SQL lab file.

## Features

- Admin sign-in with Werkzeug password hashing and session-based authentication.
- Dashboard counts for students, teachers, courses and outstanding fee balance.
- Student, teacher and course create/list screens; student deletion with FK protection.
- Attendance entry with duplicate-date upsert and attendance percentage report.
- Fee record entry and outstanding balance report.
- Department and attendance reports backed by SQL views.
- MySQL foreign keys, unique constraints, CHECK constraints and indexes.
- Trigger validation preventing marks above an exam's maximum.
- `sp_record_payment` stored procedure demonstrating transactions and row locking.
- Sample departments, students, teachers, courses and fee records.

## Requirements

- Windows 10/11, macOS or Linux
- Python 3.10+
- MySQL Server 8.0+
- VS Code (recommended)

## Setup (Windows)

1. Install and start MySQL Server. Remember the MySQL username and password.
2. Open this project folder in VS Code.
3. Open a terminal in the project root.
4. Create the database and tables:

   ```bash
   mysql -u root -p < database/schema.sql
   ```

5. Load sample data:

   ```bash
   mysql -u root -p < database/sample_data.sql
   ```

6. Copy `.env.example` to `.env` and enter your MySQL password and a private `SECRET_KEY`.
7. Create a virtual environment and install packages:

   ```powershell
   python -m venv .venv
   .venv\Scripts\activate
   pip install -r backend\requirements.txt
   ```

8. Create the first admin account:

   ```bash
   python scripts/create_admin.py
   ```

   Press Enter at the prompts to use the demo values (`admin` / `Admin@123`), or enter your own credentials. The password is stored as a secure hash.

9. Start the application:

   ```bash
   python backend/app.py
   ```

10. Open **http://127.0.0.1:5000** in your browser and sign in.

### Quick start scripts

- Windows: double-click `scripts/run_windows.bat` (after creating the MySQL database and loading the SQL files).
- macOS/Linux: run `bash scripts/run_mac_linux.sh` (after creating the MySQL database and loading the SQL files).

The scripts install Python dependencies, create/update the admin account and start Flask. They do not install or start MySQL for you.

## VS Code setup

- Open the `College_Management_System` folder.
- Select the Python interpreter inside `.venv`.
- Use the integrated terminal commands above.
- Optional extension: Python (Microsoft).

## Database design

| Table | Purpose |
|---|---|
| departments | Department master data |
| users | Application login accounts |
| students | Student master data |
| teachers | Faculty master data |
| courses | Course catalogue |
| course_offerings | Course sections per academic term |
| enrollments | Student-to-offering many-to-many bridge |
| attendance | Daily attendance by student and course |
| examinations | Exam definitions |
| marks | Student marks for each exam |
| fee_records | Fee obligations and current paid total |
| payments | Individual payment transactions |

### Relationship overview

- One department has many students, teachers and courses.
- A course has many term-based course offerings; a teacher may teach many offerings.
- Students and course offerings have a many-to-many relationship through `enrollments`.
- Students have many attendance rows, fee records and marks.
- An examination has many student marks.
- A fee record has many payment transactions.

### RDBMS concepts demonstrated

- **Normalization:** entities are separated into master and transaction tables; bridge table `enrollments` resolves many-to-many relationships.
- **Keys:** primary keys, foreign keys, unique candidate keys and composite unique keys.
- **Integrity:** NOT NULL, UNIQUE, CHECK, ENUM and referential constraints.
- **Joins and aggregation:** dashboard and report queries use joins, `COUNT`, `SUM`, `AVG`, `CASE` and `GROUP BY`.
- **Views:** `v_department_summary`, `v_student_attendance_summary`, `v_fee_balance`.
- **Indexes:** department, attendance-date and fee-due-date indexes.
- **Triggers:** marks cannot exceed an exam's maximum.
- **Stored procedure + transaction:** `sp_record_payment` locks the fee row, validates the payment, inserts the payment and updates the balance atomically.
- **Subqueries / window functions / CTEs:** examples are in `database/advanced_queries.sql`.

## Useful SQL examples

Run `database/advanced_queries.sql` in MySQL Workbench after importing the schema and sample data. It contains:
- Students above their department's average GPA (correlated subquery).
- Courses with no attendance/enrollment rows (`NOT EXISTS`).
- CTE department summary.
- Second-highest GPA per department using `DENSE_RANK()`.
- View queries and transaction examples.

Call the payment procedure like this (use a real fee record ID and a payment amount within the outstanding balance):

```sql
CALL sp_record_payment(1, 500.00, 'UPI', 'DEMO-UPI-0001');
```

## Project structure

```text
College_Management_System/
├── backend/
│   ├── app.py
│   ├── config.py
│   ├── db.py
│   ├── requirements.txt
│   ├── templates/
│   └── static/
├── database/
│   ├── schema.sql
│   ├── sample_data.sql
│   └── advanced_queries.sql
├── scripts/
│   ├── create_admin.py
│   ├── run_windows.bat
│   └── run_mac_linux.sh
├── .env.example
├── .gitignore
└── README.md
```

## Troubleshooting

- **Can't connect to MySQL:** ensure MySQL service is running; verify host, port, username and password in `.env`.
- **Unknown database:** run `database/schema.sql` first.
- **Access denied:** check the MySQL account credentials and permissions.
- **Module not found:** activate `.venv` and run `pip install -r backend/requirements.txt`.
- **Port 5000 busy:** change the port in the final `app.run(...)` line of `backend/app.py`.
- **No sample data:** run `database/sample_data.sql` after the schema.

## Security and scope notes

This is a complete academic/local-development starter project, not a production-hardened student information system. Change the demo admin password and Flask secret key. Use HTTPS, CSRF protection, role-specific authorization, audit logging, backups and stricter operational controls before any real institutional deployment. Payment entries are demonstrated through the SQL stored procedure; this project does not connect to a real payment gateway.

## License

Educational use. You may modify this project for coursework and demonstrations.
