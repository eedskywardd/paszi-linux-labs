#!/usr/bin/env bash
set -euo pipefail
cd /root/mem12/work

[[ -f rss_check.sh ]] || { echo "✗ Нет rss_check.sh."; exit 1; }
[[ -x rss_check.sh ]] || { echo "✗ rss_check.sh должен быть исполняемым."; exit 1; }
grep -q 'VmRSS' rss_check.sh || { echo "✗ Скрипт должен получать VmRSS."; exit 1; }
grep -q 'if ' rss_check.sh || { echo "✗ Скрипт должен использовать if."; exit 1; }

pid="$(cat load.pid)"
kill -0 "$pid" 2>/dev/null || { echo "✗ Учебный процесс завершён."; exit 1; }

[[ "$(tail -n 1 over_limit.txt 2>/dev/null || true)" == "STATUS=OVER_LIMIT" ]] || { echo "✗ over_limit.txt должен заканчиваться STATUS=OVER_LIMIT."; exit 1; }
[[ "$(tail -n 1 ok.txt 2>/dev/null || true)" == "STATUS=OK" ]] || { echo "✗ ok.txt должен заканчиваться STATUS=OK."; exit 1; }

echo "✓ Контроль RSS по заданному порогу работает."
