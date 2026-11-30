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
if ( tar -xOzf /srv/up01/backups/docs.tar.gz a.txt | cmp -s - /srv/up01/docs/a.txt && tar -xOzf /srv/up01/backups/docs.tar.gz b.txt | cmp -s - /srv/up01/docs/b.txt ) >/dev/null 2>&1; then echo '[PASS] Архив'; n=$((n+1)); else echo '[FAIL] Архив'; fi
if ( (cd /srv/up01/backups && sha256sum -c docs.tar.gz.sha256) ) >/dev/null 2>&1; then echo '[PASS] Контрольная сумма'; n=$((n+1)); else echo '[FAIL] Контрольная сумма'; fi
if ( [[ $(stat -c %a /srv/up01/backups/docs.tar.gz) == 600 ]] ) >/dev/null 2>&1; then echo '[PASS] Доступ'; n=$((n+1)); else echo '[FAIL] Доступ'; fi
total=3
echo "UP01-13: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/docs; printf 'alpha\n' >/srv/up01/docs/a.txt; printf 'beta\n' >/srv/up01/docs/b.txt; mkdir -p /srv/up01/backups
touch /root/UP01_READY
