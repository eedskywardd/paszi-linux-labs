#!/usr/bin/env bash
set -Eeuo pipefail
exec >/root/up01-setup.log 2>&1
mkdir -p /root/up01
rm -f /root/UP01_READY
cat >/usr/local/bin/check <<'UP01_CHECK'
#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
[[ -f /root/UP01_READY ]] || { echo 'Стенд не готов. Проверьте /root/up01-setup.log'; exit 1; }
n=0
if ( diff -q /root/up01/failed.log <(grep ' FAIL ' /srv/up01/log/events.log) ) >/dev/null 2>&1; then echo '[PASS] Отказы'; n=$((n+1)); else echo '[FAIL] Отказы'; fi
if ( diff -q /root/up01/errors.log <(grep ' ERROR ' /srv/up01/log/events.log) ) >/dev/null 2>&1; then echo '[PASS] Ошибки'; n=$((n+1)); else echo '[FAIL] Ошибки'; fi
if ( grep -Fxq FAILED=2 /root/up01/summary.txt && grep -Fxq ERRORS=1 /root/up01/summary.txt ) >/dev/null 2>&1; then echo '[PASS] Сводка'; n=$((n+1)); else echo '[FAIL] Сводка'; fi
total=3
echo "UP01-14: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/log; printf '%s\n' '2026-12-01T08:01:00 login OK alice' '2026-12-01T08:02:00 login FAIL bob' '2026-12-01T08:03:00 login FAIL bob' '2026-12-01T08:04:00 service ERROR files' '2026-12-01T08:05:00 login OK alice' >/srv/up01/log/events.log
touch /root/UP01_READY
