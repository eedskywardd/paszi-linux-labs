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
if ( grep -Fxq debug=false /srv/up01/conf/app.conf ) >/dev/null 2>&1; then echo '[PASS] Настройка'; n=$((n+1)); else echo '[FAIL] Настройка'; fi
if ( [[ $(stat -c '%U:%G:%a' /srv/up01/conf/app.conf) == root:root:640 ]] ) >/dev/null 2>&1; then echo '[PASS] Права'; n=$((n+1)); else echo '[FAIL] Права'; fi
if ( passwd -S upold | awk '{print $2}' | grep -Fxq L ) >/dev/null 2>&1; then echo '[PASS] Блокировка'; n=$((n+1)); else echo '[FAIL] Блокировка'; fi
total=3
echo "UP01-12: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/conf; echo 'debug=true' >/srv/up01/conf/app.conf; chmod 666 /srv/up01/conf/app.conf; useradd -m upold
touch /root/UP01_READY
