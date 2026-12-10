#!/usr/bin/env bash
set -Eeuo pipefail

pkill -f 'python3 /root/mem12/memory_load.py' 2>/dev/null || true
rm -rf /root/mem12
mkdir -p /root/mem12/work

cat > /root/mem12/memory_load.py <<'PY'
import os
import sys
import time

mb = int(sys.argv[1])
data = bytearray(mb * 1024 * 1024)

for i in range(0, len(data), 4096):
    data[i] = 1

print("PID=" + str(os.getpid()), flush=True)
print("ALLOCATED_MB=" + str(mb), flush=True)

while True:
    time.sleep(60)
PY

cat > /root/mem12/limited_alloc.py <<'PY'
try:
    data = bytearray(256 * 1024 * 1024)
    for i in range(0, len(data), 4096):
        data[i] = 1
    print("RESULT=ALLOCATED")
except MemoryError:
    print("RESULT=MEMORY_LIMIT")
PY

echo READY > /root/MEM12_READY
