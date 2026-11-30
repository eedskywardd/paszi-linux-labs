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
if ( curl -fsS --max-time 3 http://127.0.0.1:8081/ | grep -Fxq UP01 ) >/dev/null 2>&1; then echo '[PASS] Служба'; n=$((n+1)); else echo '[FAIL] Служба'; fi
if ( ss -H -ltn 'sport = :8081' | awk '{print $4}' | grep -Fxq 127.0.0.1:8081 && [[ $(ss -H -ltn 'sport = :8081' | wc -l) == 1 ]] ) >/dev/null 2>&1; then echo '[PASS] Локальный порт'; n=$((n+1)); else echo '[FAIL] Локальный порт'; fi
if ( grep -Fxq UP01 /root/up01/response.txt ) >/dev/null 2>&1; then echo '[PASS] Ответ'; n=$((n+1)); else echo '[FAIL] Ответ'; fi
total=3
echo "UP01-08: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/www; echo UP01 >/srv/up01/www/index.html
touch /root/UP01_READY
