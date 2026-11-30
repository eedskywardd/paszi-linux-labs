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
if ( (cd /srv/up01/docs && sha256sum -c /root/up01/expected.sha256) ) >/dev/null 2>&1; then echo '[PASS] Данные'; n=$((n+1)); else echo '[FAIL] Данные'; fi
if ( grep -Fxq 'contract.txt: OK' /root/up01/recovery.txt && grep -Fxq 'staff.txt: OK' /root/up01/recovery.txt ) >/dev/null 2>&1; then echo '[PASS] Подтверждение'; n=$((n+1)); else echo '[FAIL] Подтверждение'; fi
if ( [[ $(stat -c %a /srv/up01/docs/contract.txt) == 640 && $(stat -c %a /srv/up01/docs/staff.txt) == 640 ]] ) >/dev/null 2>&1; then echo '[PASS] Права'; n=$((n+1)); else echo '[FAIL] Права'; fi
total=3
echo "UP01-15: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/docs /srv/up01/backup; echo 'contract 247' >/srv/up01/docs/contract.txt; echo 'staff 247' >/srv/up01/docs/staff.txt; (cd /srv/up01/docs && sha256sum *.txt) >/root/up01/expected.sha256; tar -czf /srv/up01/backup/docs.tar.gz -C /srv/up01/docs .; rm /srv/up01/docs/contract.txt; echo CORRUPTED >/srv/up01/docs/staff.txt
touch /root/UP01_READY
