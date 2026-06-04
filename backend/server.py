#!/usr/bin/env python3
import json
import random
import sqlite3
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parent
DB_PATH = ROOT / "roomify.db"


def now_text():
    return time.strftime("%Y-%m-%d %H:%M:%S")


def row_to_dict(row):
    return {key: row[key] for key in row.keys()}


def connect():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db():
    with connect() as conn:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS admins (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                username TEXT NOT NULL,
                password TEXT NOT NULL,
                mobile TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS members (
                id TEXT PRIMARY KEY,
                fullname TEXT NOT NULL,
                mobile TEXT NOT NULL,
                father_mobile TEXT NOT NULL,
                aadhar TEXT NOT NULL,
                email TEXT,
                address TEXT NOT NULL,
                deposit REAL NOT NULL DEFAULT 0,
                joindate TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'pending',
                username TEXT,
                password TEXT,
                room_number TEXT,
                avatar_url TEXT,
                aadhar_doc_name TEXT,
                aadhar_doc_data TEXT,
                rent_history TEXT NOT NULL DEFAULT '[]',
                bill_history TEXT NOT NULL DEFAULT '[]',
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS bills (
                id TEXT PRIMARY KEY,
                month TEXT NOT NULL,
                amount REAL NOT NULL,
                doc_name TEXT,
                doc_data TEXT,
                status TEXT NOT NULL DEFAULT 'pending',
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS notifications (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                type TEXT NOT NULL,
                read INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL
            );
            """
        )

        admin = conn.execute("SELECT id FROM admins WHERE id = 1").fetchone()
        if not admin:
            conn.execute(
                "INSERT INTO admins (id, username, password, mobile) VALUES (1, ?, ?, ?)",
                ("admin", "admin", "9999999999"),
            )

        count = conn.execute("SELECT COUNT(*) AS c FROM members").fetchone()["c"]
        if count == 0:
            conn.execute(
                """
                INSERT INTO members (
                    id, fullname, mobile, father_mobile, aadhar, email, address,
                    deposit, joindate, status, username, password, room_number,
                    avatar_url, aadhar_doc_name, aadhar_doc_data, rent_history,
                    bill_history, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    "mem_default_aarav",
                    "Aarav Sharma",
                    "8877665544",
                    "9888777666",
                    "9988-7766-5544",
                    "aarav.sharma@email.com",
                    "Flat 204, Green Heights Residency, Mumbai",
                    8000,
                    "2026-04",
                    "approved",
                    "aarav_s",
                    "Password123",
                    "Room 204",
                    "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100&auto=format&fit=crop&q=60&ixlib=rb-4.0.3",
                    "Aadhaar_Document.pdf",
                    "",
                    json.dumps(
                        [
                            {
                                "month": "April 2026",
                                "amount": 5000,
                                "date": "2026-04-05",
                                "txId": "TXN87654321",
                                "status": "Paid",
                            }
                        ]
                    ),
                    json.dumps(
                        [
                            {
                                "month": "April 2026",
                                "amount": 350,
                                "date": "2026-04-12",
                                "txId": "TXNE876543",
                                "status": "Paid",
                            }
                        ]
                    ),
                    now_text(),
                ),
            )
            conn.execute(
                """
                INSERT INTO members (
                    id, fullname, mobile, father_mobile, aadhar, email, address,
                    deposit, joindate, status, aadhar_doc_name, aadhar_doc_data,
                    created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    "req_default_priya",
                    "Priya Patel",
                    "9876543219",
                    "9765432109",
                    "4532-1098-7654",
                    "priya.patel@email.com",
                    "Row House #4, Cyber Vista Layout, Pune",
                    6000,
                    "2026-06",
                    "pending",
                    "Aadhaar_Document.pdf",
                    "",
                    now_text(),
                ),
            )


def member_from_row(row):
    item = row_to_dict(row)
    return {
        "id": item["id"],
        "fullname": item["fullname"],
        "mobile": item["mobile"],
        "fatherMobile": item["father_mobile"],
        "aadhar": item["aadhar"],
        "email": item["email"] or "",
        "address": item["address"],
        "deposit": item["deposit"],
        "joindate": item["joindate"],
        "status": item["status"],
        "username": item["username"] or "",
        "password": item["password"] or "",
        "roomNumber": item["room_number"] or "",
        "avatarUrl": item["avatar_url"] or "",
        "aadharDocName": item["aadhar_doc_name"] or "Aadhaar_Document.pdf",
        "aadharDocData": item["aadhar_doc_data"] or "",
        "rentHistory": json.loads(item["rent_history"] or "[]"),
        "billHistory": json.loads(item["bill_history"] or "[]"),
        "timestamp": item["created_at"],
    }


def bill_from_row(row):
    item = row_to_dict(row)
    return {
        "id": item["id"],
        "month": item["month"],
        "amount": item["amount"],
        "docName": item["doc_name"] or "",
        "docData": item["doc_data"] or "",
        "timestamp": item["created_at"],
        "status": item["status"],
    }


def notification(title, body, kind):
    with connect() as conn:
        conn.execute(
            "INSERT INTO notifications (id, title, body, type, read, created_at) VALUES (?, ?, ?, ?, 0, ?)",
            (f"notif_{int(time.time() * 1000)}_{random.randint(100, 999)}", title, body, kind, now_text()),
        )


class Handler(BaseHTTPRequestHandler):
    def _send(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, DELETE, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _read_json(self):
        length = int(self.headers.get("Content-Length", 0))
        if length == 0:
            return {}
        return json.loads(self.rfile.read(length).decode())

    def do_OPTIONS(self):
        self._send(200, {"ok": True})

    def do_GET(self):
        path = urlparse(self.path).path
        if path == "/health":
            return self._send(200, {"ok": True, "message": "Roomify API running"})
        if path == "/admin/state":
            with connect() as conn:
                admin = row_to_dict(conn.execute("SELECT * FROM admins WHERE id = 1").fetchone())
                members = [member_from_row(r) for r in conn.execute("SELECT * FROM members ORDER BY created_at DESC")]
                bills = [bill_from_row(r) for r in conn.execute("SELECT * FROM bills ORDER BY created_at DESC")]
                notifs = [
                    row_to_dict(r)
                    for r in conn.execute("SELECT * FROM notifications ORDER BY created_at DESC LIMIT 100")
                ]
            return self._send(
                200,
                {
                    "admin": admin,
                    "pendingRequests": [m for m in members if m["status"] == "pending"],
                    "activeMembers": [m for m in members if m["status"] in ("approved", "deactivated")],
                    "bills": bills,
                    "notifications": notifs,
                },
            )
        self._send(404, {"error": "Not found"})

    def do_POST(self):
        path = urlparse(self.path).path
        data = self._read_json()

        if path == "/auth/login":
            username = (data.get("username") or "").strip()
            password = (data.get("password") or "").strip()
            with connect() as conn:
                admin = conn.execute("SELECT * FROM admins WHERE lower(username) = lower(?) AND password = ?", (username, password)).fetchone()
                if admin:
                    return self._send(200, {"role": "admin"})
                member = conn.execute("SELECT * FROM members WHERE username = ? AND password = ?", (username, password)).fetchone()
                if member:
                    member_data = member_from_row(member)
                    if member_data["status"] == "deactivated":
                        return self._send(403, {"error": "Account deactivated"})
                    return self._send(200, {"role": "member", "member": member_data})
            return self._send(401, {"error": "Invalid username or password"})

        if path == "/auth/mobile":
            mobile = (data.get("mobile") or "").strip()
            with connect() as conn:
                admin = conn.execute("SELECT * FROM admins WHERE mobile = ?", (mobile,)).fetchone()
                if admin:
                    return self._send(200, {"role": "admin"})
                member = conn.execute("SELECT * FROM members WHERE mobile = ? AND status IN ('approved', 'deactivated')", (mobile,)).fetchone()
                if member:
                    member_data = member_from_row(member)
                    if member_data["status"] == "deactivated":
                        return self._send(403, {"error": "Account deactivated"})
                    return self._send(200, {"role": "member", "member": member_data})
            return self._send(404, {"error": "Mobile number not registered or approved"})

        if path == "/requests":
            member_id = f"req_{int(time.time() * 1000)}"
            with connect() as conn:
                conn.execute(
                    """
                    INSERT INTO members (
                        id, fullname, mobile, father_mobile, aadhar, email, address,
                        deposit, joindate, status, aadhar_doc_name, aadhar_doc_data, created_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?, ?)
                    """,
                    (
                        member_id,
                        data["fullname"],
                        data["mobile"],
                        data["fatherMobile"],
                        data["aadhar"],
                        data.get("email", ""),
                        data["address"],
                        float(data["deposit"]),
                        data["joindate"],
                        data.get("aadharDocName", "Aadhaar_Document.pdf"),
                        data.get("aadharDocData", ""),
                        now_text(),
                    ),
                )
            notification("New Registration Request", f"{data['fullname']} requested registration.", "request")
            return self._send(201, {"ok": True, "id": member_id})

        if path == "/admin/settings":
            with connect() as conn:
                conn.execute(
                    "UPDATE admins SET username = ?, password = ?, mobile = ? WHERE id = 1",
                    (data["username"], data["password"], data["mobile"]),
                )
            return self._send(200, {"ok": True})

        if path.startswith("/admin/requests/") and path.endswith("/approve"):
            member_id = path.split("/")[3]
            with connect() as conn:
                row = conn.execute("SELECT * FROM members WHERE id = ? AND status = 'pending'", (member_id,)).fetchone()
                if not row:
                    return self._send(404, {"error": "Pending request not found"})
                count = conn.execute("SELECT COUNT(*) AS c FROM members WHERE status IN ('approved', 'deactivated')").fetchone()["c"]
                member = member_from_row(row)
                first = member["fullname"].split()[0].lower()
                username = f"{first}{100 + count}"
                password = f"pass{random.randint(100, 999)}"
                room_number = f"Room {101 + count}"
                rent_history = [
                    {
                        "month": member["joindate"],
                        "amount": 5000,
                        "date": time.strftime("%Y-%m-%d"),
                        "txId": f"TXN{int(time.time())}",
                        "status": "Paid",
                    }
                ]
                conn.execute(
                    """
                    UPDATE members SET status = 'approved', username = ?, password = ?,
                        room_number = ?, rent_history = ?, bill_history = '[]'
                    WHERE id = ?
                    """,
                    (username, password, room_number, json.dumps(rent_history), member_id),
                )
            notification("Member Approved", f"{member['fullname']} has been assigned to {room_number}.", "status")
            return self._send(200, {"ok": True, "username": username, "password": password, "roomNumber": room_number})

        if path.startswith("/admin/requests/") and path.endswith("/reject"):
            member_id = path.split("/")[3]
            with connect() as conn:
                conn.execute("DELETE FROM members WHERE id = ? AND status = 'pending'", (member_id,))
            return self._send(200, {"ok": True})

        if path.startswith("/admin/members/") and path.endswith("/status"):
            member_id = path.split("/")[3]
            status = data.get("status")
            if status not in ("approved", "deactivated"):
                return self._send(400, {"error": "Invalid status"})
            with connect() as conn:
                conn.execute("UPDATE members SET status = ? WHERE id = ?", (status, member_id))
            notification("Member Status Updated", f"Member status changed to {status}.", "status")
            return self._send(200, {"ok": True})

        if path == "/admin/bills":
            bill_id = f"bill_{int(time.time() * 1000)}"
            with connect() as conn:
                conn.execute(
                    "INSERT INTO bills (id, month, amount, doc_name, doc_data, status, created_at) VALUES (?, ?, ?, ?, ?, 'pending', ?)",
                    (bill_id, data["month"], float(data["amount"]), data.get("docName", ""), data.get("docData", ""), now_text()),
                )
            notification("Utility Bill Generated", f"Electricity bill of ₹{data['amount']} has been issued for {data['month']}.", "bill")
            return self._send(201, {"ok": True, "id": bill_id})

        if path.startswith("/members/") and "/bills/" in path and path.endswith("/pay"):
            parts = path.split("/")
            member_id = parts[2]
            bill_id = parts[4]
            with connect() as conn:
                member_row = conn.execute("SELECT * FROM members WHERE id = ?", (member_id,)).fetchone()
                bill_row = conn.execute("SELECT * FROM bills WHERE id = ?", (bill_id,)).fetchone()
                if not member_row or not bill_row:
                    return self._send(404, {"error": "Member or bill not found"})
                member = member_from_row(member_row)
                bill = bill_from_row(bill_row)
                history = member["billHistory"]
                history.append(
                    {
                        "month": bill["month"],
                        "amount": bill["amount"],
                        "date": time.strftime("%Y-%m-%d"),
                        "txId": f"TXNE{int(time.time())}",
                        "status": "Paid",
                    }
                )
                conn.execute("UPDATE bills SET status = 'paid' WHERE id = ?", (bill_id,))
                conn.execute("UPDATE members SET bill_history = ? WHERE id = ?", (json.dumps(history), member_id))
            notification("Utility Bill Paid", f"{member['fullname']} paid utility bill of ₹{bill['amount']}.", "status")
            return self._send(200, {"ok": True})

        self._send(404, {"error": "Not found"})

    def do_DELETE(self):
        path = urlparse(self.path).path
        if path.startswith("/admin/bills/"):
            bill_id = path.split("/")[3]
            with connect() as conn:
                conn.execute("DELETE FROM bills WHERE id = ?", (bill_id,))
            notification("Utility Bill Deleted", "A light bill was removed by admin.", "status")
            return self._send(200, {"ok": True})
        self._send(404, {"error": "Not found"})

    def log_message(self, fmt, *args):
        print(f"{self.address_string()} - {fmt % args}")


if __name__ == "__main__":
    init_db()
    server = ThreadingHTTPServer(("0.0.0.0", 3000), Handler)
    print("Roomify API running on http://0.0.0.0:3000")
    server.serve_forever()
