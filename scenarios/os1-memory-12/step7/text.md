# 7. Самостоятельная мини-задача: `memory_control.sh`

Создайте итоговую утилиту контроля памяти процесса.

## Подготовка

```bash
cd /root/mem12/work
mkdir -p final
cd final
pwd
```

Правильный путь:

```text
/root/mem12/work/final
```

Создайте:

```bash
nano memory_control.sh
```

После сохранения:

```bash
chmod +x memory_control.sh
```

## Аргументы

Скрипт принимает два аргумента:

```text
memory_control.sh PID LIMIT_KB
```

Если передано не два аргумента:

```text
ERROR=ARGUMENTS
```

и `exit 1`.

Если процесса с таким PID нет:

```text
ERROR=PROCESS_NOT_FOUND
```

и `exit 1`.

## Для существующего процесса

Скрипт должен получить:

- размер страницы через `getconf PAGESIZE`;
- `VmRSS`;
- `VmSize`;
- `VmSwap`;
- количество resident pages;
- сравнить RSS с переданным лимитом.

Вывод — **ровно 7 строк**:

```text
PID=<число>
PAGE_SIZE_B=<число>
RSS_KB=<число>
RSS_PAGES=<число>
VMSIZE_KB=<число>
VM_SWAP_KB=<число>
STATUS=<OK или OVER_LIMIT>
```

## Формула

Если размер страницы 4096 байт, это 4 KiB.

Количество страниц:

```text
RSS_PAGES = RSS_KB / 4
```

Но лучше вычислять размер страницы автоматически:

```bash
PAGE_SIZE=$(getconf PAGESIZE)
PAGE_KB=$((PAGE_SIZE / 1024))
```

## Проверка существования процесса

Можно использовать:

```bash
if [ ! -d "/proc/$PID" ]; then
    ...
fi
```

## Проверка результата

Получите PID:

```bash
PID=$(cat /root/mem12/work/load.pid)
```

Запустите с лимитом 20000 KiB:

```bash
./memory_control.sh "$PID" 20000
```

Так как учебный процесс занимает около 64 MiB, последняя строка должна быть:

```text
STATUS=OVER_LIMIT
```

Сохраните:

```bash
./memory_control.sh "$PID" 20000 > report.txt
touch .done
```

Проверьте:

```bash
cat report.txt
wc -l < report.txt
ls -la
```

В отчёте должно быть ровно **7 строк**.

Нажмите **CHECK**.
