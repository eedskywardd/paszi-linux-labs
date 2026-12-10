#!/usr/bin/env bash
set -euo pipefail
cd /root/mem12/work

[[ -f statm_report.txt ]] || { echo "✗ Нет statm_report.txt."; exit 1; }

total="$(sed -n 's/^TOTAL_PAGES=//p' statm_report.txt)"
resident="$(sed -n 's/^RESIDENT_PAGES=//p' statm_report.txt)"
rss_pages="$(sed -n 's/^RSS_FROM_PAGES_KB=//p' statm_report.txt)"

for value in "$total" "$resident" "$rss_pages"; do
  [[ "$value" =~ ^[0-9]+$ ]] || { echo "✗ Все значения statm_report.txt должны быть числами."; exit 1; }
done

page_kb=$(( $(getconf PAGESIZE) / 1024 ))
[[ "$rss_pages" -eq $((resident * page_kb)) ]] || { echo "✗ RSS_FROM_PAGES_KB вычислен неверно."; exit 1; }
[[ "$resident" -gt 10000 ]] || { echo "✗ RESIDENT_PAGES слишком мало для учебного процесса."; exit 1; }

echo "✓ Resident pages правильно переведены в KiB."
