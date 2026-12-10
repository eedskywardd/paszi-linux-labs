#!/usr/bin/env bash
set -Eeuo pipefail

pkill -f 'python3 /root/mem10/memory_worker.py' 2>/dev/null || true
rm -rf /root/mem10
mkdir -p /root/mem10/work

cat > /root/mem10/memory_worker.py <<'PY'
import time

data = bytearray(32 * 1024 * 1024)
for i in range(0, len(data), 4096):
    data[i] = 1

while True:
    time.sleep(60)
PY

nohup python3 /root/mem10/memory_worker.py >/root/mem10/worker.log 2>&1 &
echo $! > /root/mem10/worker.pid
sleep 1

echo READY > /root/MEM10_READY
