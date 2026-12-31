"""ask_db.py - ask the database a question in English (runs ON the lab server).

  python3 ask_db.py "who is blocking whom right now?"

A local model (Ollama, localhost only) writes ONE read-only SELECT, the database runs it as the
read-only user RAGREAD (SELECT grants only - the database itself refuses any change), and if Oracle returns an
ORA- error the model gets that error back and tries again (max 3 tries). Then a short English
explanation of the result. Nothing leaves the server.
"""
import json, os, re, subprocess, sys, time, urllib.request

MODEL = os.environ.get("SQL_MODEL", "qwen2.5-coder:7b")
H = "/opt/oracle/product/26ai/dbhomeFree"
PW = open(os.path.expanduser("~/ragread.pw")).read().strip()
EXPLAIN_MODEL = os.environ.get("EXPLAIN_MODEL", "phi4-mini")

SYSTEM = """You write Oracle Database 26ai SQL. Rules:
- ONE SELECT statement only. No semicolon, no markdown, no explanation.
- Oracle syntax: FETCH FIRST n ROWS ONLY (never LIMIT). Use NULLIF to avoid division by zero.
- Only these views and columns exist:
  V$SESSION(SID, SERIAL#, USERNAME, STATUS, BLOCKING_SESSION, EVENT, SECONDS_IN_WAIT, SQL_ID, PROGRAM)
  V$SQL(SQL_ID, SQL_TEXT, ELAPSED_TIME microseconds, EXECUTIONS)
  DBA_DATA_FILES(TABLESPACE_NAME, BYTES, MAXBYTES, AUTOEXTENSIBLE)   DBA_FREE_SPACE(TABLESPACE_NAME, BYTES)
- SQL text is only in V$SQL: join V$SESSION.SQL_ID = V$SQL.SQL_ID (use a subquery with MAX(SQL_TEXT) per SQL_ID)."""


def llm(prompt, system=SYSTEM, model=MODEL):
    body = json.dumps({"model": model, "system": system, "prompt": prompt, "stream": False,
                       "options": {"temperature": 0}}).encode()
    req = urllib.request.Request("http://127.0.0.1:11434/api/generate", body,
                                 {"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(req, timeout=300))["response"].strip()


def clean(s):
    s = re.sub(r"^```(sql)?|```$", "", s.strip(), flags=re.I | re.M).strip().rstrip(";").strip()
    return s


def sqlplus(script):
    """Run a script as RAGREAD; the password goes in through stdin, never on the command line."""
    conn = f'connect ragread/"{PW}"@localhost:1521/FREEPDB1\n'
    r = subprocess.run(["sudo", "-u", "oracle", "env", f"ORACLE_HOME={H}", f"{H}/bin/sqlplus", "-s", "/nolog"],
                       input=conn + script, capture_output=True, text=True)
    return r.stdout.strip()


def run(sql):
    if not re.match(r"(?is)^\s*(select|with)\b", sql) or re.search(r"(?i)\b(insert|update|delete|merge|drop|alter|grant|create|truncate|begin)\b", sql):
        return "REFUSED: only read-only SELECT is allowed"
    script = ("set lines 220 pages 40 feedback on\ncol sql_text format a50 trunc\ncol event format a30 trunc\n"
              f"{sql}\n/\nexit\n")
    return sqlplus(script)


def library(question):
    """Vector search in the database: the closest hand-checked query and its distance."""
    qq = question.replace("'", "''")
    script = ("set pages 0 lines 4000 long 4000 longchunksize 4000 feedback off trimspool on\n"
              "select to_char(round(d,3),'0.999') || '|' || id || '|' || replace(replace(sql_text, chr(10), ' '), chr(13), ' ')"
              " from (select id, sql_text, vector_distance(emb, vector_embedding(raglab.minilm using '" + qq + "' as data), cosine) d"
              " from raglab.verified_sql order by d fetch first 1 rows only);\nexit\n")
    out = sqlplus(script)
    if "|" not in out or re.search(r"ORA-\d+", out.split("|", 1)[0]):
        err = re.search(r"ORA-\d+[^\n]*", out)
        print("[library] lookup failed:", err.group(0) if err else out[:200])
        return 9.0, "-", ""
    dist, qid, sql = out.split("|", 2)
    return float(dist), qid, sql.strip()


q = " ".join(sys.argv[1:])
prompt = q
if os.environ.get("USE_LIBRARY", "1") == "1":
    dist, qid, ref = library(q)
    print(f"[library] closest checked query #{qid}, distance {dist}")
    if dist < 0.45:
        prompt = (f"{q}\n\nA hand-checked query for a very similar question:\n{ref}\n"
                  "If it answers the question, return it unchanged. Otherwise change as little as possible.")
for attempt in range(1, 4):
    t0 = time.time()
    sql = clean(llm(prompt))
    print(f"\n[try {attempt}] SQL written in {time.time() - t0:.1f} s:\n{sql}")
    out = run(sql)
    err = re.search(r"(ORA-\d+[^\n]*|REFUSED[^\n]*)", out)
    if not err:
        print("\n[result]\n" + out)
        break
    print(f"\n[database said] {err.group(1)}")
    if err.group(1).startswith("REFUSED"):
        sys.exit("[stopped: this assistant only reads, it never changes data]")
    prompt = f"{q}\n\nYour previous SQL:\n{sql}\nfailed with: {err.group(1)}\nWrite a corrected SELECT."
else:
    sys.exit("\n[gave up after 3 tries]")

t0 = time.time()
print("\n[explained]", llm(f"Question: {q}\nQuery result:\n{out[:3000]}\nExplain the answer for a DBA in 2-3 short sentences.",
                           system="You are a calm senior Oracle DBA.", model=EXPLAIN_MODEL),
      f"({time.time() - t0:.1f} s)")
