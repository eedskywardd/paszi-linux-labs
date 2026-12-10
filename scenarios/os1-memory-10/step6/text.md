# 6. Скрипт проверки доступной памяти

Создадим скрипт, которому передаётся **порог в KiB**.

Если доступной памяти не меньше порога — `ENOUGH`.

Если меньше — `LOW`.

Создайте:

```bash
cd /root/mem10/work
nano memcheck.sh
```

Введите:

```bash
#!/usr/bin/env bash

THRESHOLD="$1"
AVAILABLE=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)

echo "AVAILABLE_KB=$AVAILABLE"
echo "THRESHOLD_KB=$THRESHOLD"

if [ "$AVAILABLE" -ge "$THRESHOLD" ]; then
    echo "STATUS=ENOUGH"
else
    echo "STATUS=LOW"
fi
```

Команда:

```bash
awk '/^MemAvailable:/ {print $2}' /proc/meminfo
```

находит `MemAvailable:` и выводит второе поле — число в KiB.

Сделайте исполняемым:

```bash
chmod +x memcheck.sh
```

Проверьте:

```bash
./memcheck.sh 1
./memcheck.sh 999999999
```

В первом случае последняя строка:

```text
STATUS=ENOUGH
```

Во втором:

```text
STATUS=LOW
```

Сохраните:

```bash
./memcheck.sh 1 > enough.txt
./memcheck.sh 999999999 > low.txt
```

Нажмите **CHECK**.
