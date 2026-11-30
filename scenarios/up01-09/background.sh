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
if ( cmp -s /root/up01/download.txt /srv/up01/share/report.txt ) >/dev/null 2>&1; then echo '[PASS] Получение'; n=$((n+1)); else echo '[FAIL] Получение'; fi
if ( grep -Fxq ACCEPTED /srv/up01/share/reply.txt && [[ $(stat -c %U /srv/up01/share/reply.txt) == upclient ]] ) >/dev/null 2>&1; then echo '[PASS] Передача'; n=$((n+1)); else echo '[FAIL] Передача'; fi
if ( ssh -p 2222 -i /root/up01/client_key -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=3 upclient@127.0.0.1 'test -r /srv/up01/share/report.txt' ) >/dev/null 2>&1; then echo '[PASS] Ключевой доступ'; n=$((n+1)); else echo '[FAIL] Ключевой доступ'; fi
total=3
echo "UP01-09: $n/$total"
if [[ $n -eq $total ]]; then echo 'RESULT: PASS'; exit 0; else echo 'RESULT: INCOMPLETE'; exit 1; fi
UP01_CHECK
chmod 755 /usr/local/bin/check
command -v sshd >/dev/null; mkdir -p /run/sshd /srv/up01/share; useradd -m upclient; chown upclient:upclient /srv/up01/share; chmod 700 /srv/up01/share; echo CORPORATE >/srv/up01/share/report.txt; chown upclient:upclient /srv/up01/share/report.txt; ssh-keygen -q -t ed25519 -N '' -f /root/up01/client_key; ssh-keygen -A; mkdir -p /home/upclient/.ssh; cp /root/up01/client_key.pub /home/upclient/.ssh/authorized_keys; chown -R upclient:upclient /home/upclient/.ssh; chmod 700 /home/upclient/.ssh; chmod 600 /home/upclient/.ssh/authorized_keys; passwd -d upclient >/dev/null; /usr/sbin/sshd -p 2222 -o ListenAddress=127.0.0.1 -o PasswordAuthentication=no -o KbdInteractiveAuthentication=no -o PermitEmptyPasswords=no -o PermitRootLogin=no -o PidFile=/run/up01-sshd.pid
touch /root/UP01_READY
