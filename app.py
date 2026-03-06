from flask import Flask, render_template, request, redirect, session
import mysql.connector
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps

app = Flask(__name__)
app.secret_key = "medtrack_secret_key"


# ---------------- DATABASE CONNECTION ----------------
def get_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="root",   # change if needed
        database="medtrack"
    )


# ---------------- ROLE DECORATOR ----------------
def role_required(role):
    def wrapper(f):
        @wraps(f)
        def decorated(*args, **kwargs):
            if "user_id" not in session:
                return redirect("/")
            if session.get("role") != role:
                return redirect("/")
            return f(*args, **kwargs)
        return decorated
    return wrapper


# ---------------- HOME ----------------
@app.route("/")
def home():
    return render_template("login.html")


# ---------------- REGISTER ----------------
@app.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        name = request.form.get("name")
        password = request.form.get("password")
        role = request.form.get("role")

        if not name or not password or not role:
            return "All fields required"

        hashed_password = generate_password_hash(password)

        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute(
            "INSERT INTO users (name, password, role) VALUES (%s, %s, %s)",
            (name, hashed_password, role)
        )

        conn.commit()
        conn.close()

        return redirect("/")

    return render_template("register.html")


# ---------------- LOGIN ----------------
@app.route("/login", methods=["POST"])
def login():

    name = request.form.get("name")
    password = request.form.get("password")

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("SELECT * FROM users WHERE name=%s", (name,))
    user = cursor.fetchone()

    conn.close()

    if user and check_password_hash(user["password"], password):
        session["user_id"] = user["id"]
        session["role"] = user["role"]

        if user["role"] == "ADMIN":
            return redirect("/admin")
        elif user["role"] == "HOSPITAL":
            return redirect("/hospital_dashboard")
        else:
            return redirect("/dashboard")

    return "Invalid Credentials"


# ---------------- USER DASHBOARD ----------------
@app.route("/dashboard", methods=["GET", "POST"])
@role_required("USER")
def dashboard():

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    search_name = request.form.get("search_name")
    max_price = request.form.get("max_price")
    area = request.form.get("area")
    hospital_type = request.form.get("hospital_type")
    min_icu = request.form.get("min_icu")
    min_emergency = request.form.get("min_emergency")

    query = "SELECT * FROM hospitals WHERE city='Bengaluru'"
    params = []

    if search_name:
        query += " AND name LIKE %s"
        params.append(f"%{search_name}%")

    if max_price:
        query += " AND price_per_day <= %s"
        params.append(max_price)

    if area:
        query += " AND area=%s"
        params.append(area)

    if hospital_type:
        query += " AND hospital_type=%s"
        params.append(hospital_type)

    if min_icu:
        query += " AND icu_beds >= %s"
        params.append(min_icu)

    if min_emergency:
        query += " AND emergency_beds >= %s"
        params.append(min_emergency)

    cursor.execute(query, tuple(params))
    hospitals = cursor.fetchall()

    conn.close()

    return render_template("dashboard.html", hospitals=hospitals)
# ---------------- BOOK BED (POST) ----------------
@app.route("/book/<int:hospital_id>", methods=["POST"])
@role_required("USER")
def book(hospital_id):

    days = int(request.form.get("days"))

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("SELECT * FROM hospitals WHERE id=%s", (hospital_id,))
    hospital = cursor.fetchone()

    if not hospital or hospital["available_beds"] <= 0:
        conn.close()
        return "Booking Failed"

    total_price = hospital["price_per_day"] * days

    cursor.execute("""
        INSERT INTO bookings (user_id, hospital_id, days, total_price)
        VALUES (%s, %s, %s, %s)
    """, (session["user_id"], hospital_id, days, total_price))

    cursor.execute("""
        UPDATE hospitals
        SET available_beds = available_beds - 1
        WHERE id=%s
    """, (hospital_id,))

    conn.commit()
    conn.close()

    return redirect("/dashboard?success=1")
# ---------------- PAYMENT PAGE ----------------
@app.route("/payment/<int:amount>")
@role_required("USER")
def payment(amount):
    return render_template("payment.html", amount=amount)


# ---------------- PAYMENT SUCCESS ----------------
@app.route("/payment_success")
@role_required("USER")
def payment_success():
    return render_template("success.html")


# ---------------- BOOKING HISTORY ----------------
@app.route("/booking_history")
@role_required("USER")
def booking_history():

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT bookings.id, hospitals.name AS hospital_name,
               bookings.days, bookings.total_price,
               bookings.booking_date
        FROM bookings
        JOIN hospitals ON bookings.hospital_id = hospitals.id
        WHERE bookings.user_id=%s
        ORDER BY bookings.booking_date DESC
    """, (session["user_id"],))

    bookings = cursor.fetchall()

    cursor.execute("""
        SELECT SUM(total_price) AS total_spent
        FROM bookings
        WHERE user_id=%s
    """, (session["user_id"],))

    total = cursor.fetchone()["total_spent"]

    conn.close()

    return render_template("booking_history.html",
                           bookings=bookings,
                           total=total)


# ---------------- CANCEL BOOKING ----------------
@app.route("/cancel_booking/<int:booking_id>")
@role_required("USER")
def cancel_booking(booking_id):

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute(
        "SELECT hospital_id FROM bookings WHERE id=%s AND user_id=%s",
        (booking_id, session["user_id"])
    )
    booking = cursor.fetchone()

    if booking:
        hospital_id = booking["hospital_id"]

        cursor.execute("DELETE FROM bookings WHERE id=%s", (booking_id,))
        cursor.execute(
            "UPDATE hospitals SET available_beds = available_beds + 1 WHERE id=%s",
            (hospital_id,)
        )

        conn.commit()

    conn.close()
    return redirect("/booking_history")


# ---------------- HOSPITAL DASHBOARD ----------------
@app.route("/hospital_dashboard")
@role_required("HOSPITAL")
def hospital_dashboard():
    return render_template("hospital_dashboard.html")


# ---------------- ADMIN DASHBOARD ----------------
@app.route("/admin")
@role_required("ADMIN")
def admin():

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("SELECT * FROM users")
    users = cursor.fetchall()

    cursor.execute("SELECT * FROM hospitals")
    hospitals = cursor.fetchall()

    conn.close()

    return render_template("admin.html",
                           users=users,
                           hospitals=hospitals)


# ---------------- LOGOUT ----------------
@app.route("/logout")
def logout():
    session.clear()
    return redirect("/")


# ---------------- RUN ----------------
if __name__ == "__main__":
    app.run(debug=True)

