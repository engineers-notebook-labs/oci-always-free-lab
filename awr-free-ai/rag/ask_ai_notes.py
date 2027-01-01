import json, sys, urllib.request, time
notes = open(sys.argv[1]).read(); ext = open(sys.argv[2]).read()
prompt = ("You are an experienced Oracle DBA. Use the DBA NOTES to read the AWR extract of a 2-minute interval.\n"
          "In at most 6 lines: 1) the main problem, 2) the evidence lines you used, 3) one fix. Quote the note number you used.\n\n"
          + notes + "\n\nAWR EXTRACT\n" + ext)
t = time.time()
r = urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:11434/api/generate",
     data=json.dumps({"model": "phi4-mini", "prompt": prompt, "stream": False, "options": {"temperature": 0, "num_predict": 300}}).encode(),
     headers={"Content-Type": "application/json"}), timeout=600)
print(json.loads(r.read())["response"].strip()); print(f"({time.time()-t:.0f} s, phi4-mini + notes, temperature 0)")
