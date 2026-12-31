# Free YouTube analytics robot: n8n + Oracle AI Database 26ai Free + local AI + Telegram

Files for the video **"53 Videos, 15 Subscribers: I Built a Free Robot to Tell Me Why"** on The Engineer's Notebook.

- `commands.txt`: every command from the video, in order (n8n in rootless Podman, Quadlet, linger, imports)
- `sql/`: tables, `save_snapshot(json)`, `report_facts(channel, days)`, and the on-camera queries
- `workflow/`: the three n8n workflows (daily snapshot 06:00, morning report 06:30, failure alert)

Replace every `<...>` placeholder with your own values. The workflows expect your own credentials in n8n
(YouTube API key as Query Auth, Oracle database, Telegram bot); `__CHAT__` is your Telegram chat id.
Never commit keys or tokens. Independent educational material, not affiliated with or endorsed by Oracle,
n8n, Google or Telegram.
