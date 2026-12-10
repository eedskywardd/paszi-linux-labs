# 2. Подробности памяти: `/proc/meminfo`

Команда `free` показывает удобную сводку, но Linux хранит гораздо больше сведений в:

```text
/proc/meminfo
```

Посмотрите начало:

```bash
head -n 15 /proc/meminfo
```

Нас интересуют:

- `MemTotal` — общий объём RAM;
- `MemFree` — полностью свободная RAM;
- `MemAvailable` — память, доступная приложениям;
- `Buffers` — буферы ядра;
- `Cached` — файловый кэш;
- `SwapTotal` — общий объём swap;
- `SwapFree` — свободный swap.

Сохраните только эти строки:

```bash
cd /root/mem10/work

grep -E '^(MemTotal|MemFree|MemAvailable|Buffers|Cached|SwapTotal|SwapFree):' /proc/meminfo > meminfo_selected.txt
```

Проверьте:

```bash
cat meminfo_selected.txt
wc -l < meminfo_selected.txt
```

Должно быть **7 строк**.

Нажмите **CHECK**.
