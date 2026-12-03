import mysql.connector
from mysql.connector import pooling
from flask import current_app, g

_pool = None

def init_pool(app):
    global _pool
    cfg = app.config
    _pool = pooling.MySQLConnectionPool(
        pool_name="college_pool", pool_size=5,
        host=cfg["MYSQL_HOST"], port=cfg["MYSQL_PORT"],
        user=cfg["MYSQL_USER"], password=cfg["MYSQL_PASSWORD"],
        database=cfg["MYSQL_DATABASE"], autocommit=False
    )

def get_db():
    if "db" not in g:
        g.db = _pool.get_connection()
    return g.db

def close_db(_error=None):
    conn = g.pop("db", None)
    if conn is not None and conn.is_connected():
        conn.close()

def query_all(sql, params=()):
    cur = get_db().cursor(dictionary=True)
    try:
        cur.execute(sql, params)
        return cur.fetchall()
    finally:
        cur.close()

def query_one(sql, params=()):
    rows = query_all(sql, params)
    return rows[0] if rows else None

def execute(sql, params=()):
    conn = get_db()
    cur = conn.cursor()
    try:
        cur.execute(sql, params)
        conn.commit()
        return cur.lastrowid
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()
