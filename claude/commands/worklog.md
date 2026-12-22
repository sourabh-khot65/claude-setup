Read today's work log file from `~/.claude/worklog/` and present it here.

1. Get today's date in IST (UTC+5:30) using `TZ='Asia/Kolkata' date '+%Y-%m-%d'`
2. Read the file at `~/.claude/worklog/YYYY-MM-DD.txt`
3. If the file exists, display its contents formatted nicely
4. If no file exists for today, say "No work logged today yet."
