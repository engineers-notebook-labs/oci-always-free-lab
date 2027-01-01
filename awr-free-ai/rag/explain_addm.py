import json, sys, urllib.request, time, re
txt = open(sys.argv[1]).read()
m = re.search(r"(Finding 1:.*?)(?=\nFinding 2:|\Z)", txt, re.S)
f1 = m.group(1) if m else txt[:3000]
prompt = ("You are a senior Oracle DBA mentoring a junior DBA. Below is Oracle ADDM's first finding.\n"
          "In at most 5 plain-English lines: what is happening, why it hurts, and the exact next step. Do not invent numbers.\n\n" + f1)
t = time.time()
r = urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:11434/api/generate",
     data=json.dumps({"model": "phi4-mini", "prompt": prompt, "stream": False, "options": {"temperature": 0, "num_predict": 250}}).encode(),
     headers={"Content-Type": "application/json"}), timeout=600)
print(json.loads(r.read())["response"].strip()); print(f"({time.time()-t:.0f} s, phi4-mini explains ADDM)")
