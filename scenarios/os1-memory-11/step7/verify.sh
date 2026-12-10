#!/usr/bin/env bash
set -euo pipefail

d=/root/mem11/work/final
script="$d/vm_report.sh"

[[ -d "$d" ]] || { echo "✗ Каталог final не найден."; exit 1; }
[[ -f "$script" ]] || { echo "✗ Нет vm_report.sh."; exit 1; }
[[ -x "$script" ]] || { echo "✗ vm_report.sh должен быть исполняемым."; exit 1; }

first_line="$(head -n 1 "$script" | tr -d '\r')"
[[ "$first_line" == '#!/usr/bin/env bash' || "$first_line" == '#!/bin/bash' ]] || {
  echo "✗ Первая строка должна быть #!/usr/bin/env bash или #!/bin/bash."
  exit 1
}

grep -q 'getconf PAGESIZE' "$script" || { echo "✗ Нужно использовать getconf PAGESIZE."; exit 1; }
grep -q '/proc/meminfo' "$script" || { echo "✗ Нужно читать /proc/meminfo."; exit 1; }
grep -q '/root/mem11/worker.pid' "$script" || { echo "✗ Нужно читать worker.pid."; exit 1; }
grep -q '/proc/' "$script" || { echo "✗ Нужно читать данные процесса из /proc."; exit 1; }
grep -q '/proc/vmstat' "$script" || { echo "✗ Нужно читать /proc/vmstat."; exit 1; }

pid="$(cat /root/mem11/worker.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс завершён. Перезапустите сценарий."; exit 1; }

validate_report() {
  local file="$1"
  local label="$2"

  [[ -f "$file" ]] || { echo "✗ Нет $label."; return 1; }
  [[ "$(wc -l < "$file")" -eq 9 ]] || { echo "✗ В $label должно быть ровно 9 строк."; return 1; }

  local page total available swap worker_pid vmsize rss pg pgmaj
  page="$(sed -n 's/^PAGE_SIZE_B=//p' "$file")"
  total="$(sed -n 's/^MEM_TOTAL_KB=//p' "$file")"
  available="$(sed -n 's/^MEM_AVAILABLE_KB=//p' "$file")"
  swap="$(sed -n 's/^SWAP_TOTAL_KB=//p' "$file")"
  worker_pid="$(sed -n 's/^WORKER_PID=//p' "$file")"
  vmsize="$(sed -n 's/^WORKER_VMSIZE_KB=//p' "$file")"
  rss="$(sed -n 's/^WORKER_RSS_KB=//p' "$file")"
  pg="$(sed -n 's/^PGFAULT=//p' "$file")"
  pgmaj="$(sed -n 's/^PGMAJFAULT=//p' "$file")"

  for value in "$page" "$total" "$available" "$swap" "$worker_pid" "$vmsize" "$rss" "$pg" "$pgmaj"; do
    [[ "$value" =~ ^[0-9]+$ ]] || { echo "✗ В $label все значения после = должны быть числами."; return 1; }
  done

  [[ "$page" -eq "$(getconf PAGESIZE)" ]] || { echo "✗ PAGE_SIZE_B неверен."; return 1; }
  [[ "$total" -eq "$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)" ]] || { echo "✗ MEM_TOTAL_KB неверен."; return 1; }
  [[ "$swap" -eq "$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)" ]] || { echo "✗ SWAP_TOTAL_KB неверен."; return 1; }
  [[ "$worker_pid" -eq "$pid" ]] || { echo "✗ WORKER_PID неверен."; return 1; }
  [[ "$available" -gt 0 && "$available" -le "$total" ]] || { echo "✗ MEM_AVAILABLE_KB выглядит неверно."; return 1; }
  [[ "$vmsize" -ge "$rss" && "$rss" -gt 10000 ]] || { echo "✗ VmSize/RSS процесса выглядят неверно."; return 1; }
  [[ "$pg" -ge "$pgmaj" ]] || { echo "✗ PGFAULT не должен быть меньше PGMAJFAULT."; return 1; }
}

actual="$(mktemp)"
"$script" > "$actual"
validate_report "$actual" "выводе vm_report.sh" || { rm -f "$actual"; exit 1; }

validate_report "$d/report.txt" "report.txt" || { rm -f "$actual"; exit 1; }

[[ -f "$d/.done" ]] || { rm -f "$actual"; echo "✗ Скрытый файл .done не создан."; exit 1; }

rm -f "$actual"
echo "✓ ОС11 завершена. Отчёт о виртуальной памяти сформирован правильно!"
