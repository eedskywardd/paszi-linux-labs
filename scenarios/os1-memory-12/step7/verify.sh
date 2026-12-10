#!/usr/bin/env bash
set -euo pipefail

d=/root/mem12/work/final
script="$d/memory_control.sh"

[[ -d "$d" ]] || { echo "✗ Каталог final не найден."; exit 1; }
[[ -f "$script" ]] || { echo "✗ Нет memory_control.sh."; exit 1; }
[[ -x "$script" ]] || { echo "✗ memory_control.sh должен быть исполняемым."; exit 1; }

first_line="$(head -n 1 "$script" | tr -d '\r')"
[[ "$first_line" == '#!/usr/bin/env bash' || "$first_line" == '#!/bin/bash' ]] || {
  echo "✗ Первая строка должна быть #!/usr/bin/env bash или #!/bin/bash."
  exit 1
}

grep -q '\$#' "$script" || { echo "✗ Нужно проверить количество аргументов через $#."; exit 1; }
grep -q 'getconf PAGESIZE' "$script" || { echo "✗ Нужно использовать getconf PAGESIZE."; exit 1; }
grep -q 'VmRSS' "$script" || { echo "✗ Нужно получать VmRSS."; exit 1; }
grep -q 'VmSize' "$script" || { echo "✗ Нужно получать VmSize."; exit 1; }
grep -q 'VmSwap' "$script" || { echo "✗ Нужно получать VmSwap."; exit 1; }
grep -q 'if ' "$script" || { echo "✗ В скрипте должен использоваться if."; exit 1; }

set +e
noargs="$("$script" 2>&1)"
code_noargs=$?
set -e
[[ "$noargs" == "ERROR=ARGUMENTS" ]] || { echo "✗ Без аргументов должен быть ERROR=ARGUMENTS."; exit 1; }
[[ "$code_noargs" -eq 1 ]] || { echo "✗ Без аргументов код возврата должен быть 1."; exit 1; }

set +e
missing="$("$script" 999999 20000 2>&1)"
code_missing=$?
set -e
[[ "$missing" == "ERROR=PROCESS_NOT_FOUND" ]] || { echo "✗ Для несуществующего PID должен быть ERROR=PROCESS_NOT_FOUND."; exit 1; }
[[ "$code_missing" -eq 1 ]] || { echo "✗ Для несуществующего PID код возврата должен быть 1."; exit 1; }

pid="$(cat /root/mem12/work/load.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс завершён. Перезапустите сценарий."; exit 1; }

validate_report() {
  local file="$1"
  local label="$2"

  [[ -f "$file" ]] || { echo "✗ Нет $label."; return 1; }
  [[ "$(wc -l < "$file")" -eq 7 ]] || { echo "✗ В $label должно быть ровно 7 строк."; return 1; }

  local rp page rss pages vmsize swap status
  rp="$(sed -n 's/^PID=//p' "$file")"
  page="$(sed -n 's/^PAGE_SIZE_B=//p' "$file")"
  rss="$(sed -n 's/^RSS_KB=//p' "$file")"
  pages="$(sed -n 's/^RSS_PAGES=//p' "$file")"
  vmsize="$(sed -n 's/^VMSIZE_KB=//p' "$file")"
  swap="$(sed -n 's/^VM_SWAP_KB=//p' "$file")"
  status="$(sed -n 's/^STATUS=//p' "$file")"

  for value in "$rp" "$page" "$rss" "$pages" "$vmsize" "$swap"; do
    [[ "$value" =~ ^[0-9]+$ ]] || { echo "✗ Числовые поля в $label заполнены неверно."; return 1; }
  done

  [[ "$rp" -eq "$pid" ]] || { echo "✗ PID в $label неверен."; return 1; }
  [[ "$page" -eq "$(getconf PAGESIZE)" ]] || { echo "✗ PAGE_SIZE_B в $label неверен."; return 1; }

  local page_kb
  page_kb=$((page / 1024))
  [[ "$pages" -eq $((rss / page_kb)) ]] || { echo "✗ RSS_PAGES в $label вычислен неверно."; return 1; }

  [[ "$rss" -gt 40000 ]] || { echo "✗ RSS_KB учебного процесса выглядит неверно."; return 1; }
  [[ "$vmsize" -ge "$rss" ]] || { echo "✗ VMSIZE_KB должен быть не меньше RSS_KB."; return 1; }
  [[ "$status" == "OVER_LIMIT" ]] || { echo "✗ При лимите 20000 статус должен быть OVER_LIMIT."; return 1; }
}

actual="$(mktemp)"
"$script" "$pid" 20000 > "$actual"
validate_report "$actual" "выводе memory_control.sh" || { rm -f "$actual"; exit 1; }

validate_report "$d/report.txt" "report.txt" || { rm -f "$actual"; exit 1; }

[[ -f "$d/.done" ]] || { rm -f "$actual"; echo "✗ Скрытый файл .done не создан."; exit 1; }

rm -f "$actual"
echo "✓ ОС12 завершена. Контроль памяти процесса работает правильно!"
