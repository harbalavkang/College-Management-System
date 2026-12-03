from functools import wraps
from flask import Flask, render_template, request, redirect, url_for, flash, session
from werkzeug.security import check_password_hash
from mysql.connector import IntegrityError
from config import Config
from db import init_pool, get_db, close_db, query_all, query_one, execute

app = Flask(__name__)
app.config.from_object(Config)
app.teardown_appcontext(close_db)

@app.before_request
def ensure_pool():
    if not getattr(app, "_pool_ready", False):
        init_pool(app)
        app._pool_ready = True

def login_required(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        if "user_id" not in session:
            return redirect(url_for("login"))
        return fn(*args, **kwargs)
    return wrapper

@app.route("/")
def index():
    if "user_id" not in session:
        return redirect(url_for("login"))
    return redirect(url_for("dashboard"))

@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        user = query_one("SELECT id, username, password_hash, role FROM users WHERE username=%s AND is_active=1",
                         (request.form.get("username", "").strip(),))
        if user and check_password_hash(user["password_hash"], request.form.get("password", "")):
            session.clear()
            session.update(user_id=user["id"], username=user["username"], role=user["role"])
            return redirect(url_for("dashboard"))
        flash("Invalid username or password.", "error")
    return render_template("login.html")

@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))

@app.route("/dashboard")
@login_required
def dashboard():
    stats = {
        "students": query_one("SELECT COUNT(*) AS n FROM students")["n"],
        "teachers": query_one("SELECT COUNT(*) AS n FROM teachers")["n"],
        "courses": query_one("SELECT COUNT(*) AS n FROM courses")["n"],
        "pending": query_one("SELECT COALESCE(SUM(amount_due-amount_paid),0) AS n FROM fee_records")["n"],
    }
    recent = query_all("""SELECT s.student_code, s.full_name, d.department_name
                          FROM students s JOIN departments d ON d.id=s.department_id
                          ORDER BY s.created_at DESC LIMIT 5""")
    return render_template("dashboard.html", stats=stats, recent=recent)

@app.route("/students", methods=["GET", "POST"])
@login_required
def students():
    if request.method == "POST":
        try:
            execute("""INSERT INTO students(student_code, full_name, email, phone, gender, date_of_birth,
                      admission_date, department_id, semester, status)
                      VALUES(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                    (request.form["student_code"], request.form["full_name"], request.form.get("email") or None,
                     request.form.get("phone") or None, request.form.get("gender") or None,
                     request.form.get("date_of_birth") or None, request.form["admission_date"],
                     request.form["department_id"], request.form["semester"], request.form["status"]))
            flash("Student added successfully.", "success")
            return redirect(url_for("students"))
        except IntegrityError:
            flash("Student code or email already exists. Check the values and try again.", "error")
    rows = query_all("""SELECT s.*, d.department_name FROM students s
                        JOIN departments d ON d.id=s.department_id
                        ORDER BY s.id DESC""")
    depts = query_all("SELECT id, department_name FROM departments ORDER BY department_name")
    return render_template("students.html", students=rows, departments=depts)

@app.post("/students/<int:student_id>/delete")
@login_required
def delete_student(student_id):
    try:
        execute("DELETE FROM students WHERE id=%s", (student_id,))
        flash("Student deleted.", "success")
    except IntegrityError:
        flash("Cannot delete this student because related academic or payment records exist.", "error")
    return redirect(url_for("students"))

@app.route("/teachers", methods=["GET", "POST"])
@login_required
def teachers():
    if request.method == "POST":
        try:
            execute("""INSERT INTO teachers(employee_code, full_name, email, phone, department_id, hire_date)
                       VALUES(%s,%s,%s,%s,%s,%s)""",
                    (request.form["employee_code"], request.form["full_name"], request.form.get("email") or None,
                     request.form.get("phone") or None, request.form["department_id"], request.form["hire_date"]))
            flash("Teacher added successfully.", "success")
            return redirect(url_for("teachers"))
        except IntegrityError:
            flash("Employee code or email already exists.", "error")
    rows = query_all("""SELECT t.*, d.department_name FROM teachers t
                        JOIN departments d ON d.id=t.department_id ORDER BY t.id DESC""")
    depts = query_all("SELECT id, department_name FROM departments ORDER BY department_name")
    return render_template("teachers.html", teachers=rows, departments=depts)

@app.route("/courses", methods=["GET", "POST"])
@login_required
def courses():
    if request.method == "POST":
        try:
            execute("""INSERT INTO courses(course_code, course_name, department_id, credits, capacity)
                       VALUES(%s,%s,%s,%s,%s)""",
                    (request.form["course_code"], request.form["course_name"], request.form["department_id"],
                     request.form["credits"], request.form["capacity"]))
            flash("Course added successfully.", "success")
            return redirect(url_for("courses"))
        except IntegrityError:
            flash("Course code already exists or the department is invalid.", "error")
    rows = query_all("""SELECT c.*, d.department_name FROM courses c
                        JOIN departments d ON d.id=c.department_id ORDER BY c.id DESC""")
    depts = query_all("SELECT id, department_name FROM departments ORDER BY department_name")
    return render_template("courses.html", courses=rows, departments=depts)

@app.route("/attendance", methods=["GET", "POST"])
@login_required
def attendance():
    if request.method == "POST":
        try:
            execute("""INSERT INTO attendance(student_id, course_id, attendance_date, status, marked_by)
                       VALUES(%s,%s,%s,%s,%s)
                       ON DUPLICATE KEY UPDATE status=VALUES(status), marked_by=VALUES(marked_by)""",
                    (request.form["student_id"], request.form["course_id"], request.form["attendance_date"],
                     request.form["status"], session["user_id"]))
            flash("Attendance saved.", "success")
            return redirect(url_for("attendance"))
        except IntegrityError:
            flash("Invalid student or course selection.", "error")
    students_list = query_all("SELECT id, student_code, full_name FROM students WHERE status='Active' ORDER BY full_name")
    courses_list = query_all("SELECT id, course_code, course_name FROM courses ORDER BY course_name")
    rows = query_all("""SELECT a.attendance_date, a.status, s.full_name, c.course_name
                        FROM attendance a JOIN students s ON s.id=a.student_id
                        JOIN courses c ON c.id=a.course_id
                        ORDER BY a.attendance_date DESC, a.id DESC LIMIT 100""")
    return render_template("attendance.html", students=students_list, courses=courses_list, records=rows)

@app.route("/fees", methods=["GET", "POST"])
@login_required
def fees():
    if request.method == "POST":
        try:
            execute("""INSERT INTO fee_records(student_id, academic_year, fee_type, amount_due, amount_paid, due_date)
                       VALUES(%s,%s,%s,%s,%s,%s)""",
                    (request.form["student_id"], request.form["academic_year"], request.form["fee_type"],
                     request.form["amount_due"], request.form.get("amount_paid") or 0, request.form["due_date"]))
            flash("Fee record added.", "success")
            return redirect(url_for("fees"))
        except IntegrityError:
            flash("Unable to add fee record. Check the student and values.", "error")
    students_list = query_all("SELECT id, student_code, full_name FROM students ORDER BY full_name")
    rows = query_all("""SELECT f.*, s.full_name, s.student_code,
                        (f.amount_due-f.amount_paid) AS balance
                        FROM fee_records f JOIN students s ON s.id=f.student_id
                        ORDER BY f.id DESC""")
    return render_template("fees.html", students=students_list, records=rows)

@app.route("/reports")
@login_required
def reports():
    dept = query_all("SELECT * FROM v_department_summary ORDER BY department_name")
    attendance_stats = query_all("SELECT * FROM v_student_attendance_summary ORDER BY full_name")
    return render_template("reports.html", departments=dept, attendance=attendance_stats)

@app.errorhandler(500)
def server_error(_error):
    return render_template("error.html"), 500

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
