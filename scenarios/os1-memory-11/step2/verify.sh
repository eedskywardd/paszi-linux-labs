#!/usr/bin/env bash
set -euo pipefail
cd /root/mem11/work

[[ -f virtual_memory.txt ]] || { echo "✗ Нет virtual_memory.txt."; exit 1; }

pid="$(cat /root/mem11/worker.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс завершён. Перезапустите сценарий."; exit 1; }

for field in Name Pid VmSize VmRSS VmData VmSwap; do
  grep -q "^$field:" virtual_memory.txt || { echo "✗ В virtual_memory.txt нет поля $field."; exit 1; }
done

rss="$(awk '/^VmRSS:/ {print $2}' virtual_memory.txt)"
vmsize="$(awk '/^VmSize:/ {print $2}' virtual_memory.txt)"
[[ "$rss" =~ ^[0-9]+$ && "$rss" -gt 10000 ]] || { echo "✗ VmRSS выглядит неверно."; exit 1; }
[[ "$vmsize" =~ ^[0-9]+$ && "$vmsize" -ge "$rss" ]] || { echo "✗ VmSize должен быть числом и не меньше VmRSS."; exit 1; }

echo "✓ Виртуальная и физическая память процесса исследованы."
