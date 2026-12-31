"""assistant_web.py - one small page for the three assistants (runs ON the lab server).

  python3 assistant_web.py        then, on YOUR computer:  ssh -L 8080:127.0.0.1:8080 opc@<server>
                                  and open http://localhost:8080

It listens on 127.0.0.1 only, so nothing is open to the internet: the page is reachable only through
your SSH tunnel. Python standard library only (nothing to install).

  Notes    -> ask_notes()  in the database (RAG over our RAC notes)
  Database -> ask_db.py    (English -> read-only SELECT as RAGREAD)
  Log      -> ask_log()    in the database (RAG over the alert log)
"""
import html, os, subprocess, urllib.parse
from http.server import BaseHTTPRequestHandler, HTTPServer

H = "/opt/oracle/product/26ai/dbhomeFree"
HERE = os.path.dirname(os.path.abspath(__file__))
PW = open(os.path.expanduser("~/raglab.pw")).read().strip()


def ask_sql(func, question):
    """Call ask_notes / ask_log as RAGLAB; the password goes in through stdin, never on the command line."""
    q = question.replace("'", "''")
    script = (f'connect raglab/"{PW}"@localhost:1521/FREEPDB1\n'
              "set long 20000 longchunksize 20000 pages 0 lines 4000 trimout on feedback off\n"
              f"select {func}('{q}') from dual;\nexit\n")
    r = subprocess.run(["sudo", "-u", "oracle", "env", f"ORACLE_HOME={H}", f"{H}/bin/sqlplus", "-s", "/nolog"],
                       input=script, capture_output=True, text=True, timeout=900)
    return r.stdout.strip()


def ask_db(question):
    r = subprocess.run(["python3", os.path.join(HERE, "ask_db.py"), question],
                       capture_output=True, text=True, timeout=900)
    return (r.stdout + r.stderr).strip()


TABS = {"notes": ("Notes", lambda q: ask_sql("ask_notes", q)),
        "db": ("Database", ask_db),
        "log": ("Log", lambda q: ask_sql("ask_log", q))}

PAGE = """<!doctype html><html><head><meta charset="utf-8"><title>2 AM Database Assistant</title>
<style>
body{{font:18px system-ui,sans-serif;background:#0f172a;color:#e2e8f0;margin:0;padding:32px 48px}}
h1{{font-size:28px;margin:0 0 18px}} .tabs a{{display:inline-block;padding:10px 22px;margin-right:8px;border-radius:10px 10px 0 0;
background:#1e293b;color:#94a3b8;text-decoration:none;font-weight:600}} .tabs a.on{{background:#334155;color:#fff}}
form{{background:#334155;padding:18px;border-radius:0 10px 10px 10px;display:flex;gap:12px}}
input{{flex:1;font-size:18px;padding:12px;border-radius:8px;border:0}} button{{font-size:18px;padding:12px 26px;border:0;
border-radius:8px;background:#22c55e;color:#04120a;font-weight:700}}
pre{{background:#020617;padding:20px;border-radius:10px;white-space:pre-wrap;font-size:16px;line-height:1.45;margin-top:18px}}
.q{{color:#facc15;margin-top:18px}}
</style></head><body><h1>The 2 AM Database Assistant</h1>
<div class="tabs">{tabs}</div>
<form method="get"><input type="hidden" name="tab" value="{tab}">
<input name="q" value="{q}" placeholder="Ask in plain English..." autofocus><button>Ask</button></form>
{answer}</body></html>"""


class Page(BaseHTTPRequestHandler):
    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        if u.path != "/":
            self.send_error(404); return
        p = urllib.parse.parse_qs(u.query)
        tab = p.get("tab", ["notes"])[0]
        tab = tab if tab in TABS else "notes"
        q = p.get("q", [""])[0].strip()[:300]
        answer = ""
        if q:
            out = TABS[tab][1](q)
            answer = f'<div class="q">Q: {html.escape(q)}</div><pre>{html.escape(out)}</pre>'
        tabs = "".join(f'<a class="{"on" if k == tab else ""}" href="/?tab={k}">{v[0]}</a>' for k, v in TABS.items())
        body = PAGE.format(tabs=tabs, tab=tab, q=html.escape(q), answer=answer).encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print("[web]", self.address_string(), fmt % args, flush=True)


if __name__ == "__main__":
    print("Listening on 127.0.0.1:8080 only (use an SSH tunnel). Ctrl+C to stop.", flush=True)
    try:
        HTTPServer(("127.0.0.1", 8080), Page).serve_forever()
    except KeyboardInterrupt:
        print("\nstopped.")
