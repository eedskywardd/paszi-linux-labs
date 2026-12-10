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

total="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
available="$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)"
swap="$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)"
rss="$(ps -p "$pid" -o rss= | xargs)"

expected="$(mktemp)"
{
  echo "MEM_TOTAL_KB=$total"
  echo "MEM_AVAILABLE_KB=$available"
  echo "SWAP_TOTAL_KB=$swap"
  echo "WORKER_PID=$pid"
  echo "WORKER_RSS_KB=$rss"
} > "$expected"

actual="$(mktemp)"
"$script" > "$actual"

cmp -s "$expected" "$actual" || {
  echo "✗ Вывод memory_report.sh неверный."
  echo "Ожидаются ровно 5 строк с показателями памяти."
  rm -f "$expected" "$actual"
  exit 1
}

[[ -f "$d/report.txt" ]] || { rm -f "$expected" "$actual"; echo "✗ Нет report.txt."; exit 1; }
cmp -s "$expected" "$d/report.txt" || {
  rm -f "$expected" "$actual"
  echo "✗ report.txt устарел или заполнен неверно. Выполните ./memory_report.sh > report.txt ещё раз."
  exit 1
}

[[ "$(wc -l < "$d/report.txt")" -eq 5 ]] || { rm -f "$expected" "$actual"; echo "✗ В report.txt должно быть ровно 5 строк."; exit 1; }
[[ -f "$d/.done" ]] || { rm -f "$expected" "$actual"; echo "✗ Скрытый файл .done не создан."; exit 1; }

rm -f "$expected" "$actual"
echo "✓ ОС10 завершена. Отчёт о памяти сформирован правильно!"
