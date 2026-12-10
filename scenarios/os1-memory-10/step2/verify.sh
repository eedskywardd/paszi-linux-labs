#!/usr/bin/env bash
set -euo pipefail
cd /root/mem10/work

[[ -f meminfo_selected.txt ]] || { echo "✗ Нет meminfo_selected.txt."; exit 1; }

for field in MemTotal MemFree MemAvailable Buffers Cached SwapTotal SwapFree; do
  grep -q "^\${field}:" meminfo_selected.txt || { echo "✗ В meminfo_selected.txt нет поля \${field}."; exit 1; }
done

[[ "$(wc -l < meminfo_selected.txt)" -eq 7 ]] || { echo "✗ В meminfo_selected.txt должно быть ровно 7 строк."; exit 1; }

echo "✓ Основные поля /proc/meminfo найдены."
