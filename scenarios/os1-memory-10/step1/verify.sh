#!/usr/bin/env bash
set -euo pipefail
cd /root/mem10/work

[[ -f free.txt ]] || { echo "✗ Нет free.txt."; exit 1; }
[[ -f free_summary.txt ]] || { echo "✗ Нет free_summary.txt."; exit 1; }
grep -q '^Mem:' free_summary.txt || { echo "✗ В free_summary.txt нет строки Mem:."; exit 1; }
grep -q '^Swap:' free_summary.txt || { echo "✗ В free_summary.txt нет строки Swap:."; exit 1; }
[[ "$(wc -l < free_summary.txt)" -eq 2 ]] || { echo "✗ В free_summary.txt должно быть ровно 2 строки."; exit 1; }

echo "✓ Общая информация о памяти получена."
