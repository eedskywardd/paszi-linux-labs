#!/usr/bin/env bash
set -euo pipefail
cd /root/mem11/work

[[ -f faults_before.txt ]] || { echo "✗ Нет faults_before.txt."; exit 1; }
grep -q '^pgfault ' faults_before.txt || { echo "✗ Нет счётчика pgfault."; exit 1; }
grep -q '^pgmajfault ' faults_before.txt || { echo "✗ Нет счётчика pgmajfault."; exit 1; }

pg="$(awk '/^pgfault / {print $2}' faults_before.txt)"
maj="$(awk '/^pgmajfault / {print $2}' faults_before.txt)"
[[ "$pg" =~ ^[0-9]+$ ]] || { echo "✗ pgfault должен быть числом."; exit 1; }
[[ "$maj" =~ ^[0-9]+$ ]] || { echo "✗ pgmajfault должен быть числом."; exit 1; }
[[ "$pg" -ge "$maj" ]] || { echo "✗ pgfault не должен быть меньше pgmajfault."; exit 1; }

echo "✓ Системные счётчики page fault найдены."
