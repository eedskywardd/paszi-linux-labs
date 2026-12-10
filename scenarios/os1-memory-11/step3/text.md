# 3. Swap: есть ли подкачка в системе

**Swap** — область на диске, которую ОС может использовать как дополнительное место для страниц памяти.

Посмотрите общую сводку:

```bash
free -h
```

Отдельно swap:

```bash
grep -E '^(SwapTotal|SwapFree):' /proc/meminfo
```

Список активных swap-областей:

```bash
swapon --show
```

И системный файл:

```bash
cat /proc/swaps
```

Важно:

> В контейнере Killercoda активный swap может отсутствовать. Это не ошибка. В таком случае `SwapTotal` будет равен 0, а `swapon --show` может ничего не вывести.

Сохраните:

```bash
cd /root/mem11/work

grep -E '^(SwapTotal|SwapFree):' /proc/meminfo > swap_summary.txt
cat /proc/swaps > swaps.txt
```

Проверьте:

```bash
cat swap_summary.txt
cat swaps.txt
```

Нажмите **CHECK**.
