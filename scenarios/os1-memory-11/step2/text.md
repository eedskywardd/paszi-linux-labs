# 2. Виртуальная память процесса

У процесса есть виртуальное адресное пространство.

Это **не означает**, что весь его виртуальный объём физически находится в RAM.

Посмотрим учебный процесс.

```bash
PID=$(cat /root/mem11/worker.pid)
grep -E '^(Name|Pid|VmSize|VmRSS|VmData|VmSwap):' /proc/$PID/status
```

Основные поля:

- `VmSize` — общий размер виртуального адресного пространства;
- `VmRSS` — сколько памяти процесса сейчас реально находится в RAM;
- `VmData` — память сегмента данных;
- `VmSwap` — сколько памяти этого процесса находится в swap.

Обычно `VmSize` больше `VmRSS`.

Сохраните:

```bash
cd /root/mem11/work

PID=$(cat /root/mem11/worker.pid)
grep -E '^(Name|Pid|VmSize|VmRSS|VmData|VmSwap):' /proc/$PID/status > virtual_memory.txt
```

Проверьте:

```bash
cat virtual_memory.txt
```

Нажмите **CHECK**.
