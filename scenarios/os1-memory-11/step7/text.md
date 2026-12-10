# 7. Самостоятельная мини-задача: `vm_report.sh`

Создайте итоговый отчёт о виртуальной памяти.

## Подготовка

```bash
cd /root/mem11/work
mkdir -p final
cd final
pwd
```

Правильный путь:

```text
/root/mem11/work/final
```

Создайте:

```bash
nano vm_report.sh
```

После сохранения:

```bash
chmod +x vm_report.sh
```

## Скрипт должен получить

1. размер страницы через `getconf PAGESIZE`;
2. `MemTotal` из `/proc/meminfo`;
3. `MemAvailable`;
4. `SwapTotal`;
5. PID учебного процесса;
6. `VmSize` процесса;
7. `VmRSS` процесса;
8. системные `pgfault` и `pgmajfault`.

## Вывод — ровно 9 строк

```text
PAGE_SIZE_B=<число>
MEM_TOTAL_KB=<число>
MEM_AVAILABLE_KB=<число>
SWAP_TOTAL_KB=<число>
WORKER_PID=<число>
WORKER_VMSIZE_KB=<число>
WORKER_RSS_KB=<число>
PGFAULT=<число>
PGMAJFAULT=<число>
```

## Что обязательно использовать

- `getconf PAGESIZE`;
- `/proc/meminfo`;
- `/root/mem11/worker.pid`;
- `/proc/$PID/status`;
- `/proc/vmstat`.

## Подсказка

Для `VmRSS`:

```bash
awk '/^VmRSS:/ {print $2}' /proc/$PID/status
```

Для `pgfault`:

```bash
awk '/^pgfault / {print $2}' /proc/vmstat
```

## Проверка

```bash
./vm_report.sh
./vm_report.sh > report.txt
touch .done
```

Затем:

```bash
cat report.txt
wc -l < report.txt
ls -la
```

Должно быть ровно **9 строк**.

Нажмите **CHECK**.
