# 3. Смотрим память процесса через `/proc`

У каждого процесса Linux есть каталог:

```text
/proc/PID
```

Возьмём PID нашей нагрузки:

```bash
PID=$(cat /root/mem12/work/load.pid)
```

Посмотрим основные поля:

```bash
grep -E '^(Name|Pid|VmSize|VmRSS|VmData|VmSwap):' /proc/$PID/status
```

Напоминание:

- `VmSize` — виртуальный размер процесса;
- `VmRSS` — память, реально находящаяся в RAM;
- `VmData` — область данных процесса;
- `VmSwap` — страницы процесса, находящиеся в swap.

Сохраните:

```bash
cd /root/mem12/work

PID=$(cat load.pid)
grep -E '^(Name|Pid|VmSize|VmRSS|VmData|VmSwap):' /proc/$PID/status > load_status.txt
```

Проверьте:

```bash
cat load_status.txt
```

Нажмите **CHECK**.
