#!/usr/bin/env bash
set -euo pipefail
cd /root/mem12/work

[[ -f before_free.txt ]] || { echo "✗ Нет before_free.txt."; exit 1; }
[[ -f before_available.txt ]] || { echo "✗ Нет before_available.txt."; exit 1; }

value="$(sed -n 's/^MEM_AVAILABLE_KB=//p' before_available.txt)"
[[ "$value" =~ ^[0-9]+$ ]] || { echo "✗ MEM_AVAILABLE_KB должен быть числом."; exit 1; }
[[ "$value" -gt 0 ]] || { echo "✗ MEM_AVAILABLE_KB должен быть больше нуля."; exit 1; }
grep -q '^Mem:' before_free.txt || { echo "✗ В before_free.txt нет строки Mem:."; exit 1; }

echo "✓ Исходное состояние памяти зафиксировано."
