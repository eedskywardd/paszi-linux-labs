#!/usr/bin/env bash
set -euo pipefail
cd /root/mem10/work

[[ -f memcheck.sh ]] || { echo "✗ Нет memcheck.sh."; exit 1; }
[[ -x memcheck.sh ]] || { echo "✗ memcheck.sh должен быть исполняемым."; exit 1; }
grep -q 'MemAvailable' memcheck.sh || { echo "✗ Скрипт должен получать MemAvailable."; exit 1; }
grep -q 'awk ' memcheck.sh || { echo "✗ В memcheck.sh должна использоваться команда awk."; exit 1; }
grep -q 'if ' memcheck.sh || { echo "✗ В memcheck.sh должна быть проверка if."; exit 1; }

[[ "$(tail -n 1 enough.txt 2>/dev/null || true)" == "STATUS=ENOUGH" ]] || { echo "✗ enough.txt должен заканчиваться STATUS=ENOUGH."; exit 1; }
[[ "$(tail -n 1 low.txt 2>/dev/null || true)" == "STATUS=LOW" ]] || { echo "✗ low.txt должен заканчиваться STATUS=LOW."; exit 1; }

echo "✓ Скрипт проверки доступной памяти работает."
