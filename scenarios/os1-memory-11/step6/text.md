# 6. Page fault конкретного процесса

Общие счётчики есть в `/proc/vmstat`, но ядро хранит статистику и для каждого процесса.

Возьмём PID учебного процесса:

```bash
PID=$(cat /root/mem11/worker.pid)
```

Файл:

```text
/proc/PID/stat
```

содержит множество числовых полей.

Для нас важны:

- поле 10 — minor faults процесса;
- поле 12 — major faults процесса.

Получим их:

```bash
awk '{print "MINOR_FAULTS="$10; print "MAJOR_FAULTS="$12}' /proc/$PID/stat
```

Сохраните:

```bash
cd /root/mem11/work

PID=$(cat /root/mem11/worker.pid)
awk '{print "MINOR_FAULTS="$10; print "MAJOR_FAULTS="$12}' /proc/$PID/stat > process_faults.txt
```

Проверьте:

```bash
cat process_faults.txt
```

Нажмите **CHECK**.
