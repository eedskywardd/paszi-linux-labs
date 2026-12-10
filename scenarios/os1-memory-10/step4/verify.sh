#!/usr/bin/env bash
set -euo pipefail
cd /root/mem10/work

[[ -f vmstat.txt ]] || { echo "✗ Нет vmstat.txt."; exit 1; }
grep -q 'swpd' vmstat.txt || { echo "✗ В vmstat.txt не найден столбец swpd."; exit 1; }
grep -q 'free' vmstat.txt || { echo "✗ В vmstat.txt не найден столбец free."; exit 1; }
grep -q 'cache' vmstat.txt || { echo "✗ В vmstat.txt не найден столбец cache."; exit 1; }
[[ "$(wc -l < vmstat.txt)" -ge 5 ]] || { echo "✗ В vmstat.txt должно быть не менее 5 строк."; exit 1; }

echo "✓ vmstat записал динамику состояния памяти."
