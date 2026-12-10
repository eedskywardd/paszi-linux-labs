# 5. Ограничиваем виртуальную память через `ulimit`

Bash позволяет задать ограничения ресурсам процессов.

Посмотрите текущие ограничения:

```bash
ulimit -a
```

Нас интересует:

```bash
ulimit -v
```

`-v` — максимальный объём виртуальной памяти процесса в KiB.

Мы не будем менять ограничение всей вашей оболочки. Запустим эксперимент в отдельной подоболочке:

```bash
(
    ulimit -v 65536
    echo "VM_LIMIT_KB=$(ulimit -v)"
    python3 -S /root/mem12/limited_alloc.py
)
```

Здесь лимит:

```text
65536 KiB = 64 MiB
```

А программа пытается выделить 96 MiB.

Поэтому ожидаемый результат:

```text
VM_LIMIT_KB=65536
RESULT=MEMORY_LIMIT
```

Сохраните:

```bash
cd /root/mem12/work

(
    ulimit -v 65536
    echo "VM_LIMIT_KB=$(ulimit -v)"
    python3 -S /root/mem12/limited_alloc.py
) > limit_test.txt
```

Проверьте:

```bash
cat limit_test.txt
```

Нажмите **CHECK**.
