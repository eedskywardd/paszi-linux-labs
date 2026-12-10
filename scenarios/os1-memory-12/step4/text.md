# 4. `statm`: считаем память в страницах

Файл:

```text
/proc/PID/statm
```

показывает память процесса **в страницах**, а не в KiB.

Посмотрите:

```bash
PID=$(cat /root/mem12/work/load.pid)
cat /proc/$PID/statm
```

Первое число — общий размер программы в страницах.

Второе число — resident pages, то есть страницы, находящиеся в RAM.

Получим первые два значения:

```bash
read TOTAL_PAGES RESIDENT_PAGES REST < /proc/$PID/statm
echo "TOTAL_PAGES=$TOTAL_PAGES"
echo "RESIDENT_PAGES=$RESIDENT_PAGES"
```

Теперь узнаем размер страницы:

```bash
PAGE_SIZE=$(getconf PAGESIZE)
PAGE_KB=$((PAGE_SIZE / 1024))
```

И переведём resident pages в KiB:

```bash
RSS_FROM_PAGES_KB=$((RESIDENT_PAGES * PAGE_KB))
```

Сохраните отчёт:

```bash
cd /root/mem12/work

PID=$(cat load.pid)
read TOTAL_PAGES RESIDENT_PAGES REST < /proc/$PID/statm
PAGE_SIZE=$(getconf PAGESIZE)
PAGE_KB=$((PAGE_SIZE / 1024))

echo "TOTAL_PAGES=$TOTAL_PAGES" > statm_report.txt
echo "RESIDENT_PAGES=$RESIDENT_PAGES" >> statm_report.txt
echo "RSS_FROM_PAGES_KB=$((RESIDENT_PAGES * PAGE_KB))" >> statm_report.txt
```

Проверьте:

```bash
cat statm_report.txt
```

Нажмите **CHECK**.
