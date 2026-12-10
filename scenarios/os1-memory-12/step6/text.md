# 6. Скрипт контроля RSS по порогу

Теперь создадим простой мониторинг процесса.

Скрипту передадим:

1. PID;
2. допустимый RSS в KiB.

Создайте:

```bash
cd /root/mem12/work
nano rss_check.sh
```

Введите:

```bash
#!/usr/bin/env bash

PID="$1"
LIMIT="$2"

RSS=$(awk '/^VmRSS:/ {print $2}' /proc/$PID/status)

echo "PID=$PID"
echo "RSS_KB=$RSS"
echo "LIMIT_KB=$LIMIT"

if [ "$RSS" -gt "$LIMIT" ]; then
    echo "STATUS=OVER_LIMIT"
else
    echo "STATUS=OK"
fi
```

Сделайте исполняемым:

```bash
chmod +x rss_check.sh
```

Получите PID нагрузки:

```bash
PID=$(cat load.pid)
```

Проверка с маленьким лимитом:

```bash
./rss_check.sh "$PID" 20000
```

Последняя строка должна быть:

```text
STATUS=OVER_LIMIT
```

Проверка с большим лимитом:

```bash
./rss_check.sh "$PID" 200000
```

Последняя строка:

```text
STATUS=OK
```

Сохраните:

```bash
./rss_check.sh "$PID" 20000 > over_limit.txt
./rss_check.sh "$PID" 200000 > ok.txt
```

Нажмите **CHECK**.
