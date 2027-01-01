# AWR report explained: free AI vs Oracle ADDM

Files for the video **"I Gave a Free AI My AWR Report. Oracle's ADDM Did Better."** on The Engineer's Notebook.

I planted three classic problems in Oracle AI Database 26ai Free, then asked two judges to find them: a small
free local AI (phi4-mini on Ollama) reading a ~30-line AWR extract, and Oracle's own advisor, ADDM.

| Judge | Right next step |
|---|---|
| Free AI alone | 0 of 3 |
| Free AI + my tuning notes | 1 of 3 |
| Oracle ADDM | 3 of 3 |
| Free AI explaining ADDM's finding | 3 of 3 |

The rule I use now: **Oracle finds the problem, the small AI explains it, a human checks and decides.**
One small free server, my own runs: not a benchmark.

## What's here

- `commands.txt`: every command from the video, in order
- `sql/`: the lab tables, the three loads and their fixes, the AWR extract, ADDM, AWR dump export/load/report
- `sys.sh`, `extract.sh`, `addm.sh`, `run_load.sh`: small helpers (run SQL as SYSDBA in FREEPDB1, load + snapshots)
- `ask_ai.py`: the free AI alone · `rag/`: my 7 tuning notes, the notes round, the "explain ADDM" round
- `robot/`: the nightly DB-health robot (user AWRBOT, `health_facts(hours)` returning ADDM findings as JSON, n8n workflow)

`awr_extract.sql` here skips wait lines with zero seconds. In the video the AI misread such a line.

## Before you use it

- **Licence:** 26ai Free includes the Diagnostics and Tuning Packs. On Enterprise Edition, AWR and ADDM need the
  paid Diagnostics Pack, and the SQL Tuning Advisor also needs the paid Tuning Pack.
- **Lab only.** The loads are built to hurt a database. An AWR dump holds SQL text, schema and host names:
  a dump from work stays at work and never goes into a public AI chat.
- Passwords are typed at hidden prompts or read from files only you can read. Replace every `<...>` and
  `__CHAT__` (your Telegram chat id) with your own values. Never commit keys or tokens.

Built together with an AI agent (Claude), on my rules.
Independent educational material, not affiliated with or endorsed by Oracle, n8n, Ollama or Telegram.
