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
if ( grep -Fxq PORT=8082 /root/up01/service.conf ) >/dev/null 2>&1; then echo '[PASS] Конфигурация'; n=$((n+1)); else echo '[FAIL] Конфигурация'; fi
if ( curl -fsS --max-time 3 http://127.0.0.1:8082/ | grep -Fxq SERVICE_OK ) >/dev/null 2>&1; then echo '[PASS] Работоспособность'; n=$((n+1)); else echo '[FAIL] Работоспособность'; fi
if ( grep -Fxq SERVICE_OK /root/up01/service-test.txt && [[ $(ss -H -ltn 'sport = :8082' | awk '{print $4}') == 127.0.0.1:8082 ]] ) >/dev/null 2>&1; then echo '[PASS] Подтверждение'; n=$((n+1)); else echo '[FAIL] Подтверждение'; fi
total=3
echo "UP01-17: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/www; echo SERVICE_OK >/srv/up01/www/index.html; printf 'PORT=9999\n' >/root/up01/service.conf
touch /root/UP01_READY
