#!/usr/bin/env bash
set -euo pipefail
cd /root/mem11/work

[[ -f process_faults.txt ]] || { echo "✗ Нет process_faults.txt."; exit 1; }

pid="$(cat /root/mem11/worker.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс завершён."; exit 1; }

minor="$(sed -n 's/^MINOR_FAULTS=//p' process_faults.txt)"
major="$(sed -n 's/^MAJOR_FAULTS=//p' process_faults.txt)"

[[ "$minor" =~ ^[0-9]+$ ]] || { echo "✗ MINOR_FAULTS должен быть числом."; exit 1; }
[[ "$major" =~ ^[0-9]+$ ]] || { echo "✗ MAJOR_FAULTS должен быть числом."; exit 1; }
[[ "$minor" -gt 0 ]] || { echo "✗ У учебного процесса должны быть minor faults."; exit 1; }

echo "✓ Page fault конкретного процесса исследованы."
