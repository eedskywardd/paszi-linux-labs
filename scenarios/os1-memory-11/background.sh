#!/usr/bin/env bash
set -Eeuo pipefail

pkill -f 'python3 /root/mem11/virtual_worker.py' 2>/dev/null || true
rm -rf /root/mem11
mkdir -p /root/mem11/work

cat > /root/mem11/virtual_worker.py <<'PY'
import time

data = bytearray(48 * 1024 * 1024)
for i in range(0, len(data), 4096):
    data[i] = 1

while True:
    time.sleep(60)
PY

cat > /root/mem11/page_touch.py <<'PY'
page_size = 4096
data = bytearray(64 * 1024 * 1024)

for i in range(0, len(data), page_size):
    data[i] = 1

print("TOUCHED_PAGES=" + str(len(data) // page_size))
PY

nohup python3 /root/mem11/virtual_worker.py >/root/mem11/worker.log 2>&1 &
echo $! > /root/mem11/worker.pid
sleep 1

echo READY > /root/MEM11_READY
