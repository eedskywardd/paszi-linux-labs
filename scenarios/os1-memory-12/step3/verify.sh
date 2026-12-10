#!/usr/bin/env bash
set -euo pipefail
cd /root/mem12/work

[[ -f load_status.txt ]] || { echo "✗ Нет load_status.txt."; exit 1; }

pid="$(cat load.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс больше не работает."; exit 1; }

for field in Name Pid VmSize VmRSS VmData VmSwap; do
  grep -q "^$field:" load_status.txt || { echo "✗ В load_status.txt нет поля $field."; exit 1; }
done

rss="$(awk '/^VmRSS:/ {print $2}' load_status.txt)"
vmsize="$(awk '/^VmSize:/ {print $2}' load_status.txt)"
[[ "$rss" =~ ^[0-9]+$ && "$rss" -gt 40000 ]] || { echo "✗ VmRSS выглядит неверно."; exit 1; }
[[ "$vmsize" =~ ^[0-9]+$ && "$vmsize" -ge "$rss" ]] || { echo "✗ VmSize должен быть не меньше VmRSS."; exit 1; }

echo "✓ Память процесса исследована через /proc."
