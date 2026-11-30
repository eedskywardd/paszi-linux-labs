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
if ( ip netns exec upfw iptables -S INPUT | grep -Fxq -- '-P INPUT DROP' ) >/dev/null 2>&1; then echo '[PASS] Политика'; n=$((n+1)); else echo '[FAIL] Политика'; fi
if ( ip netns exec upfw iptables -C INPUT -i lo -j ACCEPT && ip netns exec upfw iptables -C INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT ) >/dev/null 2>&1; then echo '[PASS] Loopback и соединения'; n=$((n+1)); else echo '[FAIL] Loopback и соединения'; fi
if ( ip netns exec upfw iptables -C INPUT -p tcp --dport 8443 -j ACCEPT ) >/dev/null 2>&1; then echo '[PASS] Порт'; n=$((n+1)); else echo '[FAIL] Порт'; fi
total=3
echo "UP01-10: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
command -v iptables >/dev/null; ip netns add upfw; ip -n upfw link set lo up
touch /root/UP01_READY
