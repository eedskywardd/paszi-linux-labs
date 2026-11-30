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
if ( ip -n upclient -o -4 addr show dev upc | grep -Fq '10.77.0.20/24' ) >/dev/null 2>&1; then echo '[PASS] Адрес'; n=$((n+1)); else echo '[FAIL] Адрес'; fi
if ( ip -n upclient link show upc | grep -Eq '<[^>]*UP' ) >/dev/null 2>&1; then echo '[PASS] Интерфейс'; n=$((n+1)); else echo '[FAIL] Интерфейс'; fi
if ( ip netns exec upclient ping -c 1 -W 2 10.77.0.10 ) >/dev/null 2>&1; then echo '[PASS] Связность'; n=$((n+1)); else echo '[FAIL] Связность'; fi
total=3
echo "UP01-07: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
ip netns add upclient; ip netns add upserver; ip link add upc type veth peer name ups; ip link set upc netns upclient; ip link set ups netns upserver; ip -n upserver addr add 10.77.0.10/24 dev ups; ip -n upserver link set ups up; ip -n upserver link set lo up
touch /root/UP01_READY
