import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "backend"))
from werkzeug.security import generate_password_hash
from dotenv import load_dotenv
import mysql.connector
load_dotenv()
conn = mysql.connector.connect(
 host=os.getenv("MYSQL_HOST","127.0.0.1"), port=int(os.getenv("MYSQL_PORT","3306")),
 user=os.getenv("MYSQL_USER","root"), password=os.getenv("MYSQL_PASSWORD",""),
 database=os.getenv("MYSQL_DATABASE","college_management"))
cur = conn.cursor()
username = input("Admin username [admin]: ").strip() or "admin"
password = input("Admin password [Admin@123]: ") or "Admin@123"
cur.execute("""INSERT INTO users(username,password_hash,role) VALUES(%s,%s,'Admin')
 ON DUPLICATE KEY UPDATE password_hash=VALUES(password_hash), role='Admin', is_active=1""",
 (username, generate_password_hash(password)))
conn.commit()
cur.close(); conn.close()
print(f"Admin account '{username}' created/updated.")
