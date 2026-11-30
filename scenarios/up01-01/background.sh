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
if ( grep -Fxq "CPU=$(nproc)" /root/up01/inventory ) >/dev/null 2>&1; then echo '[PASS] CPU'; n=$((n+1)); else echo '[FAIL] CPU'; fi
if ( grep -Fxq "RAM_KB=$(awk '/^MemTotal:/{print $2}' /proc/meminfo)" /root/up01/inventory ) >/dev/null 2>&1; then echo '[PASS] RAM'; n=$((n+1)); else echo '[FAIL] RAM'; fi
if ( grep -Fxq "KERNEL=$(uname -r)" /root/up01/inventory ) >/dev/null 2>&1; then echo '[PASS] Ядро'; n=$((n+1)); else echo '[FAIL] Ядро'; fi
total=3
echo "UP01-01: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
:
touch /root/UP01_READY
