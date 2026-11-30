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
if ( [[ $(stat -c '%U:%G:%a' /srv/up01/finance) == root:upfinance:770 ]] ) >/dev/null 2>&1; then echo '[PASS] Каталог'; n=$((n+1)); else echo '[FAIL] Каталог'; fi
if ( [[ $(stat -c '%U:%G:%a' /srv/up01/finance/budget.txt) == root:upfinance:660 ]] ) >/dev/null 2>&1; then echo '[PASS] Файл'; n=$((n+1)); else echo '[FAIL] Файл'; fi
if ( runuser -u upalice -- test -r /srv/up01/finance/budget.txt && runuser -u upalice -- test -w /srv/up01/finance/budget.txt && ! runuser -u upbob -- test -r /srv/up01/finance/budget.txt ) >/dev/null 2>&1; then echo '[PASS] Проверка ролей'; n=$((n+1)); else echo '[FAIL] Проверка ролей'; fi
total=3
echo "UP01-05: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
groupadd upfinance; useradd -m -G upfinance upalice; useradd -m upbob; mkdir -p /srv/up01/finance; echo budget >/srv/up01/finance/budget.txt; chmod 777 /srv/up01/finance; chmod 666 /srv/up01/finance/budget.txt
touch /root/UP01_READY
