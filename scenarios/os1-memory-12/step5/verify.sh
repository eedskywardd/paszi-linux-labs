#!/usr/bin/env bash
set -euo pipefail
cd /root/mem12/work

[[ -f limit_test.txt ]] || { echo "✗ Нет limit_test.txt."; exit 1; }
grep -qx 'VM_LIMIT_KB=196608' limit_test.txt || { echo "✗ В limit_test.txt должен быть VM_LIMIT_KB=196608."; exit 1; }
grep -qx 'RESULT=MEMORY_LIMIT' limit_test.txt || { echo "✗ Программа должна получить ограничение памяти и вывести RESULT=MEMORY_LIMIT."; exit 1; }
[[ "$(wc -l < limit_test.txt)" -eq 2 ]] || { echo "✗ В limit_test.txt должно быть ровно 2 строки."; exit 1; }

echo "✓ Ограничение виртуальной памяти через ulimit сработало."
