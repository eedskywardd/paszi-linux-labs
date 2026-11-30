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
if ( cmp -s /srv/up01/docs/report.txt /srv/up01/backup/report.txt ) >/dev/null 2>&1; then echo '[PASS] Данные'; n=$((n+1)); else echo '[FAIL] Данные'; fi
if ( [[ $(stat -c '%U:%G:%a' /srv/up01/docs) == root:upstaff:770 && $(stat -c '%U:%G:%a' /srv/up01/docs/report.txt) == root:upstaff:660 ]] && runuser -u upworker -- test -w /srv/up01/docs/report.txt && ! runuser -u upguest -- test -r /srv/up01/docs/report.txt ) >/dev/null 2>&1; then echo '[PASS] Разграничение'; n=$((n+1)); else echo '[FAIL] Разграничение'; fi
if ( grep -Fxq debug=false /srv/up01/app.conf && [[ $(stat -c '%U:%G:%a' /srv/up01/app.conf) == root:root:640 ]] ) >/dev/null 2>&1; then echo '[PASS] Конфигурация'; n=$((n+1)); else echo '[FAIL] Конфигурация'; fi
if ( tar -xOzf /srv/up01/backup/final.tar.gz report.txt | cmp -s - /srv/up01/docs/report.txt ) >/dev/null 2>&1; then echo '[PASS] Копия'; n=$((n+1)); else echo '[FAIL] Копия'; fi
total=4
echo "UP01-18: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
groupadd upstaff; useradd -m -G upstaff upworker; useradd -m upguest; mkdir -p /srv/up01/docs /srv/up01/backup; echo CONFIDENTIAL >/srv/up01/docs/report.txt; cp /srv/up01/docs/report.txt /srv/up01/backup/report.txt; echo DAMAGED >/srv/up01/docs/report.txt; chmod 777 /srv/up01/docs; chmod 666 /srv/up01/docs/report.txt; echo debug=true >/srv/up01/app.conf; chmod 666 /srv/up01/app.conf
touch /root/UP01_READY
