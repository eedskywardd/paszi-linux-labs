#!/usr/bin/env bash
set -euo pipefail
cd /root/mem10/work

[[ -f worker_memory.txt ]] || { echo "✗ Нет worker_memory.txt."; exit 1; }

pid="$(cat /root/mem10/worker.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс больше не работает. Перезапустите сценарий."; exit 1; }

grep -Eq 'PID|COMMAND|%MEM|RSS|VSZ' worker_memory.txt || { echo "✗ В worker_memory.txt нет заголовков ps."; exit 1; }
grep -Eq "^[[:space:]]*$pid[[:space:]]" worker_memory.txt || { echo "✗ В worker_memory.txt нет учебного PID $pid."; exit 1; }

rss="$(ps -p "$pid" -o rss= | xargs)"
[[ "$rss" =~ ^[0-9]+$ && "$rss" -gt 10000 ]] || { echo "✗ RSS учебного процесса выглядит неверно."; exit 1; }

echo "✓ Память конкретного процесса исследована."
