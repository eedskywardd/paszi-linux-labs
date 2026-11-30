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
if ( grep -Eq '^MEMORY=[1-9][0-9]*$' /root/up01/resources.txt && grep -Eq '^DISK=([0-9]|[1-9][0-9]|100)$' /root/up01/resources.txt && grep -Eq '^PROCESSES=[1-9][0-9]*$' /root/up01/resources.txt ) >/dev/null 2>&1; then echo '[PASS] Сведения'; n=$((n+1)); else echo '[FAIL] Сведения'; fi
if ( [[ ! -e /srv/up01/data/cache.bin ]] ) >/dev/null 2>&1; then echo '[PASS] Кэш удалён'; n=$((n+1)); else echo '[FAIL] Кэш удалён'; fi
if ( grep -Fxq important /srv/up01/data/keep.txt ) >/dev/null 2>&1; then echo '[PASS] Данные сохранены'; n=$((n+1)); else echo '[FAIL] Данные сохранены'; fi
total=3
echo "UP01-16: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/data; truncate -s 20M /srv/up01/data/cache.bin; echo 'important' >/srv/up01/data/keep.txt
touch /root/UP01_READY
