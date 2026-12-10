#!/usr/bin/env bash
set -euo pipefail
cd /root/mem11/work

[[ -f page_size.txt ]] || { echo "✗ Нет page_size.txt."; exit 1; }
[[ -f pages_per_mib.txt ]] || { echo "✗ Нет pages_per_mib.txt."; exit 1; }

page_size="$(getconf PAGESIZE)"
[[ "$(cat page_size.txt)" == "$page_size" ]] || { echo "✗ page_size.txt должен содержать реальный размер страницы."; exit 1; }

expected=$((1048576 / page_size))
[[ "$(cat pages_per_mib.txt)" == "PAGES_PER_MIB=$expected" ]] || { echo "✗ Неверно вычислено количество страниц в 1 MiB."; exit 1; }

echo "✓ Размер страницы памяти определён правильно."
