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
if ( grep -Fxq SITE=college /etc/up01/site.conf && grep -Fxq ROLE=workstation /etc/up01/site.conf ) >/dev/null 2>&1; then echo '[PASS] Конфигурация'; n=$((n+1)); else echo '[FAIL] Конфигурация'; fi
if ( [[ $(stat -c %a /opt/up01/bin) == 755 ]] ) >/dev/null 2>&1; then echo '[PASS] Каталог'; n=$((n+1)); else echo '[FAIL] Каталог'; fi
if ( [[ -x /opt/up01/bin/health ]] && [[ $(/opt/up01/bin/health) == OK ]] ) >/dev/null 2>&1; then echo '[PASS] Утилита'; n=$((n+1)); else echo '[FAIL] Утилита'; fi
total=3
echo "UP01-03: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
:
touch /root/UP01_READY
