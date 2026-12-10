# 7. Самостоятельная мини-задача: `memory_report.sh`

Теперь создайте итоговую утилиту диагностики памяти.

## Подготовка

```bash
cd /root/mem10/work
mkdir -p final
cd final
pwd
```

Правильный путь:

```text
/root/mem10/work/final
```

Создайте файл **именно с таким именем**:

```bash
nano memory_report.sh
```

После сохранения:

```bash
chmod +x memory_report.sh
```

## Задача

Скрипт должен самостоятельно получить:

1. общий объём RAM из `MemTotal`;
2. доступную RAM из `MemAvailable`;
3. общий объём swap из `SwapTotal`;
4. PID учебного процесса из `/root/mem10/worker.pid`;
5. RSS этого процесса через `ps`.

Вывод должен состоять **ровно из 5 строк**:

```text
MEM_TOTAL_KB=<значение>
MEM_AVAILABLE_KB=<значение>
SWAP_TOTAL_KB=<значение>
WORKER_PID=<значение>
WORKER_RSS_KB=<значение>
```

## Что обязательно использовать

- `/proc/meminfo`;
- `MemTotal`;
- `MemAvailable`;
- `SwapTotal`;
- `/root/mem10/worker.pid`;
- `ps`;
- `rss`.

## Подсказка

Число из `MemTotal` можно получить так же, как в прошлом шаге получали `MemAvailable`.

Для RSS:

```bash
ps -p "$PID" -o rss=
```

Чтобы убрать лишние пробелы, можно добавить:

```bash
| xargs
```

## Проверка

```bash
./memory_report.sh
./memory_report.sh > report.txt
touch .done
```

Затем:

```bash
pwd
cat memory_report.sh
cat report.txt
wc -l < report.txt
ls -la
```

В `report.txt` должно быть ровно **5 строк**.

Нажмите **CHECK**.
