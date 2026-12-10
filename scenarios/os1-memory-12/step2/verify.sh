#!/usr/bin/env bash
set -euo pipefail
cd /root/mem12/work

[[ -f load.pid ]] || { echo "✗ Нет load.pid."; exit 1; }
[[ -f load.log ]] || { echo "✗ Нет load.log."; exit 1; }

pid="$(cat load.pid)"
[[ "$pid" =~ ^[0-9]+$ ]] || { echo "✗ load.pid должен содержать PID."; exit 1; }
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс не работает."; exit 1; }

grep -q '^ALLOCATED_MB=64$' load.log || { echo "✗ Процесс должен быть запущен с объёмом 64 MiB."; exit 1; }

rss="$(ps -p "$pid" -o rss= | xargs)"
[[ "$rss" =~ ^[0-9]+$ && "$rss" -gt 40000 ]] || { echo "✗ RSS процесса слишком мал. Проверьте запуск memory_load.py 64."; exit 1; }

echo "✓ Контролируемая нагрузка 64 MiB создана."
