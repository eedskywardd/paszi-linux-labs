#!/usr/bin/env bash
set -euo pipefail
cd /root/mem11/work

for f in pgfault_before.txt pgfault_after.txt pgfault_delta.txt; do
  [[ -f "$f" ]] || { echo "✗ Нет файла $f."; exit 1; }
done

before="$(cat pgfault_before.txt)"
after="$(cat pgfault_after.txt)"
delta="$(sed -n 's/^PGFAULT_DELTA=//p' pgfault_delta.txt)"

[[ "$before" =~ ^[0-9]+$ ]] || { echo "✗ pgfault_before.txt должен содержать число."; exit 1; }
[[ "$after" =~ ^[0-9]+$ ]] || { echo "✗ pgfault_after.txt должен содержать число."; exit 1; }
[[ "$delta" =~ ^[0-9]+$ ]] || { echo "✗ PGFAULT_DELTA должен быть числом."; exit 1; }
[[ "$after" -gt "$before" ]] || { echo "✗ После обращения к новым страницам pgfault должен увеличиться."; exit 1; }
[[ "$delta" -eq $((after - before)) ]] || { echo "✗ PGFAULT_DELTA посчитан неверно."; exit 1; }
[[ "$delta" -gt 0 ]] || { echo "✗ PGFAULT_DELTA должен быть больше нуля."; exit 1; }

echo "✓ Изменение счётчика page fault зафиксировано."
