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
if ( grep -Fxq b.txt /root/up01/affected.txt ) >/dev/null 2>&1; then echo '[PASS] Идентификация'; n=$((n+1)); else echo '[FAIL] Идентификация'; fi
if ( (cd /srv/up01/docs && sha256sum -c /root/up01/baseline.sha256) ) >/dev/null 2>&1; then echo '[PASS] Целостность'; n=$((n+1)); else echo '[FAIL] Целостность'; fi
if ( grep -Fxq 'a.txt: OK' /root/up01/verify.txt && grep -Fxq 'b.txt: OK' /root/up01/verify.txt ) >/dev/null 2>&1; then echo '[PASS] Отчёт'; n=$((n+1)); else echo '[FAIL] Отчёт'; fi
total=3
echo "UP01-11: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
mkdir -p /srv/up01/docs; echo 'document A' >/srv/up01/docs/a.txt; echo 'document B' >/srv/up01/docs/b.txt; (cd /srv/up01/docs; sha256sum a.txt b.txt) >/root/up01/baseline.sha256; cp /srv/up01/docs/b.txt /root/up01/backup-b.txt; echo CHANGED >/srv/up01/docs/b.txt
touch /root/UP01_READY
