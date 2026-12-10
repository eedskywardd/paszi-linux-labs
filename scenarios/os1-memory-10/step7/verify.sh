#!/usr/bin/env bash
set -euo pipefail

d=/root/mem10/work/final
script="$d/memory_report.sh"

[[ -d "$d" ]] || { echo "✗ Каталог final не найден."; exit 1; }
[[ -f "$script" ]] || { echo "✗ Нет memory_report.sh."; exit 1; }
[[ -x "$script" ]] || { echo "✗ memory_report.sh должен быть исполняемым."; exit 1; }

first_line="$(head -n 1 "$script" | tr -d '\r')"
[[ "$first_line" == '#!/usr/bin/env bash' || "$first_line" == '#!/bin/bash' ]] || {
  echo "✗ Первая строка должна быть #!/usr/bin/env bash или #!/bin/bash."
  exit 1
}

grep -q '/proc/meminfo' "$script" || { echo "✗ Скрипт должен читать /proc/meminfo."; exit 1; }
grep -q 'MemTotal' "$script" || { echo "✗ Скрипт должен получать MemTotal."; exit 1; }
grep -q 'MemAvailable' "$script" || { echo "✗ Скрипт должен получать MemAvailable."; exit 1; }
grep -q 'SwapTotal' "$script" || { echo "✗ Скрипт должен получать SwapTotal."; exit 1; }
grep -q '/root/mem10/worker.pid' "$script" || { echo "✗ Скрипт должен читать worker.pid."; exit 1; }
grep -q 'ps ' "$script" || { echo "✗ Скрипт должен использовать ps."; exit 1; }
grep -q 'rss' "$script" || { echo "✗ Скрипт должен получать RSS."; exit 1; }

pid="$(cat /root/mem10/worker.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс завершён. Перезапустите сценарий."; exit 1; }

current_total="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
current_swap="$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)"

validate_report() {
  local file="$1"
  local label="$2"

  [[ -f "$file" ]] || { echo "✗ Нет $label."; return 1; }
  [[ "$(wc -l < "$file")" -eq 5 ]] || { echo "✗ В $label должно быть ровно 5 строк."; return 1; }

  local total available swap worker_pid rss
  total="$(sed -n 's/^MEM_TOTAL_KB=//p' "$file")"
  available="$(sed -n 's/^MEM_AVAILABLE_KB=//p' "$file")"
  swap="$(sed -n 's/^SWAP_TOTAL_KB=//p' "$file")"
  worker_pid="$(sed -n 's/^WORKER_PID=//p' "$file")"
  rss="$(sed -n 's/^WORKER_RSS_KB=//p' "$file")"

  for value in "$total" "$available" "$swap" "$worker_pid" "$rss"; do
    [[ "$value" =~ ^[0-9]+$ ]] || { echo "✗ В $label все значения после = должны быть числами."; return 1; }
  done

  [[ "$total" -eq "$current_total" ]] || { echo "✗ MEM_TOTAL_KB в $label неверен."; return 1; }
  [[ "$swap" -eq "$current_swap" ]] || { echo "✗ SWAP_TOTAL_KB в $label неверен."; return 1; }
  [[ "$worker_pid" -eq "$pid" ]] || { echo "✗ WORKER_PID в $label должен совпадать с worker.pid."; return 1; }
  [[ "$available" -gt 0 && "$available" -le "$total" ]] || { echo "✗ MEM_AVAILABLE_KB в $label выглядит неверно."; return 1; }
  [[ "$rss" -gt 10000 && "$rss" -lt "$total" ]] || { echo "✗ WORKER_RSS_KB в $label выглядит неверно."; return 1; }
}

actual="$(mktemp)"
"$script" > "$actual"
validate_report "$actual" "выводе memory_report.sh" || { rm -f "$actual"; exit 1; }

validate_report "$d/report.txt" "report.txt" || { rm -f "$actual"; exit 1; }

[[ -f "$d/.done" ]] || { rm -f "$actual"; echo "✗ Скрытый файл .done не создан."; exit 1; }

rm -f "$actual"
echo "✓ ОС10 завершена. Отчёт о памяти сформирован правильно!"
