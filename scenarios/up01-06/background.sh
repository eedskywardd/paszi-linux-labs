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
if ( [[ $(stat -c '%G:%a' /srv/up01/shared) == upteam:2770 ]] ) >/dev/null 2>&1; then echo '[PASS] Общий каталог'; n=$((n+1)); else echo '[FAIL] Общий каталог'; fi
if ( [[ $(stat -c '%U:%G' /srv/up01/shared/note.txt) == upalice:upteam ]] ) >/dev/null 2>&1; then echo '[PASS] Наследование'; n=$((n+1)); else echo '[FAIL] Наследование'; fi
if ( runuser -u upbob -- test -w /srv/up01/shared/note.txt && ! runuser -u upguest -- test -x /srv/up01/shared ) >/dev/null 2>&1; then echo '[PASS] Реальный доступ'; n=$((n+1)); else echo '[FAIL] Реальный доступ'; fi
total=3
echo "UP01-06: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
groupadd upteam; useradd -m -G upteam upalice; useradd -m -G upteam upbob; useradd -m upguest; mkdir -p /srv/up01/shared; chmod 777 /srv/up01/shared
touch /root/UP01_READY
