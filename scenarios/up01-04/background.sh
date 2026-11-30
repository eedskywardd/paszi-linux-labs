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
if ( id upalice && id upbob && [[ -d /home/upalice && -d /home/upbob ]] ) >/dev/null 2>&1; then echo '[PASS] Пользователи'; n=$((n+1)); else echo '[FAIL] Пользователи'; fi
if ( id -nG upalice | tr ' ' '\n' | grep -Fxq upfinance ) >/dev/null 2>&1; then echo '[PASS] Группы'; n=$((n+1)); else echo '[FAIL] Группы'; fi
if ( id -nG upbob | tr ' ' '\n' | grep -Fxq uphr && ! id -nG upbob | tr ' ' '\n' | grep -Eq '^(upfinance|sudo)$' && ! id -nG upalice | tr ' ' '\n' | grep -Eq '^(uphr|sudo)$' ) >/dev/null 2>&1; then echo '[PASS] Разделение'; n=$((n+1)); else echo '[FAIL] Разделение'; fi
total=3
echo "UP01-04: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
:
touch /root/UP01_READY
