"""Ask the local model WITHOUT any notes (temperature 0, so the same question gives the same answer).

  python3 ask_plain.py "your question"      or      python3 ask_plain.py questions.txt
"""
import json, os, sys, time, urllib.request

MODEL = os.environ.get("MODEL", "phi4-mini")


def ask(q):
    body = json.dumps({"model": MODEL, "prompt": q + " Answer in at most 4 sentences.", "stream": False,
                       "options": {"temperature": 0}}).encode()
    t0 = time.time()
    d = json.load(urllib.request.urlopen(urllib.request.Request(
        "http://127.0.0.1:11434/api/generate", body, {"Content-Type": "application/json"}), timeout=600))
    rate = d["eval_count"] / d["eval_duration"] * 1e9
    print(f"\nQ: {q}\nA: {d['response'].strip()}\n   ({time.time() - t0:.0f} s, {rate:.1f} tokens/s, {MODEL}, no notes)")


arg = " ".join(sys.argv[1:])
qs = [l.strip() for l in open(arg) if l.strip()] if os.path.isfile(arg) else [arg]
for i, q in enumerate(qs, 1):
    print(f"--- question {i} of {len(qs)}")
    ask(q)
