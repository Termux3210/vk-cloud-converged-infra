# Extended fork of https://github.com/mmumshad/simple-webapp-flask
# Upstream routes ("/", "/how-are-you") preserved.
# Added: /health (HAProxy check), /db (MySQL), APP_PORT override.
from flask import Flask, jsonify
import os
import mysql.connector

app = Flask(__name__)

INSTANCE_NAME = os.environ.get("APP_INSTANCE_NAME", "app-1")
DB_CONFIG = {
    "host": os.environ.get("APP_DB_HOST", "127.0.0.1"),
    "port": int(os.environ.get("APP_DB_PORT", "3306")),
    "user": os.environ.get("APP_DB_USER", "appuser"),
    "password": os.environ.get("APP_DB_PASSWORD", ""),
    "database": os.environ.get("APP_DB_NAME", "appdb"),
}


@app.route("/")
def main():
    return "Welcome to {}!".format(INSTANCE_NAME)


@app.route("/how-are-you")
def hello():
    return "I am good, how about you?"


@app.route("/health")
def health():
    return "OK"


@app.route("/db")
def db_status():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cur = conn.cursor()
        cur.execute(
            "CREATE TABLE IF NOT EXISTS visits ("
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, "
            "instance VARCHAR(64) NOT NULL, "
            "ts DATETIME DEFAULT CURRENT_TIMESTAMP)"
        )
        cur.execute("INSERT INTO visits (instance) VALUES (%s)", (INSTANCE_NAME,))
        cur.execute("SELECT VERSION()")
        version = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM visits")
        visits = cur.fetchone()[0]
        conn.commit()
        cur.close()
        conn.close()
        return jsonify(instance=INSTANCE_NAME, db_version=version,
                       db_host=DB_CONFIG["host"], visits=visits)
    except Exception as exc:
        return jsonify(instance=INSTANCE_NAME, error=str(exc)), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("APP_PORT", "5000")))
