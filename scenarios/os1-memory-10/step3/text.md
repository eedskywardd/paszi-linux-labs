# 3. Память конкретного процесса: RSS и VSZ

На стенде уже работает учебный процесс Python.

Посмотрите его PID:

```bash
cat /root/mem10/worker.pid
```

Сохраним PID:

```bash
PID=$(cat /root/mem10/worker.pid)
echo "$PID"
```

Теперь посмотрим память процесса:

```bash
ps -p "$PID" -o pid,comm,%mem,rss,vsz
```

Поля:

- `PID` — идентификатор процесса;
- `COMMAND` — имя процесса;
- `%MEM` — доля физической памяти;
- `RSS` — реально находящаяся в RAM память процесса;
- `VSZ` — размер виртуального адресного пространства.

RSS и VSZ выводятся в KiB.

Сохраните:

```bash
cd /root/mem10/work

PID=$(cat /root/mem10/worker.pid)
ps -p "$PID" -o pid,comm,%mem,rss,vsz > worker_memory.txt
```

Проверьте:

```bash
cat worker_memory.txt
```

Нажмите **CHECK**.
