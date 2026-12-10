#!/usr/bin/env bash
set -euo pipefail
cd /root/mem10/work

[[ -f top_memory.txt ]] || { echo "✗ Нет top_memory.txt."; exit 1; }
grep -q '%MEM' top_memory.txt || { echo "✗ В top_memory.txt нет столбца %MEM."; exit 1; }
grep -Eq '(KiB|MiB|GiB) Mem' top_memory.txt || { echo "✗ В top_memory.txt не найдена сводка памяти."; exit 1; }

echo "✓ Снимок процессов по использованию памяти сохранён."
