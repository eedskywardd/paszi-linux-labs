# 5. Создаём обращения к новым страницам памяти

Теперь посмотрим, как изменится общий счётчик page fault.

Сначала сохраним текущее значение:

```bash
cd /root/mem11/work

awk '/^pgfault / {print $2}' /proc/vmstat > pgfault_before.txt
```

Теперь запустим подготовленную программу:

```bash
python3 /root/mem11/page_touch.py
```

Она выделяет 64 MiB памяти и обращается к каждой странице.

Вы увидите примерно:

```text
TOUCHED_PAGES=16384
```

Сохраним новый счётчик:

```bash
awk '/^pgfault / {print $2}' /proc/vmstat > pgfault_after.txt
```

Посчитаем разницу:

```bash
BEFORE=$(cat pgfault_before.txt)
AFTER=$(cat pgfault_after.txt)

echo "PGFAULT_DELTA=$((AFTER - BEFORE))" > pgfault_delta.txt
```

Проверьте:

```bash
cat pgfault_before.txt
cat pgfault_after.txt
cat pgfault_delta.txt
```

Значение `PGFAULT_DELTA` должно быть больше нуля.

Нажмите **CHECK**.
