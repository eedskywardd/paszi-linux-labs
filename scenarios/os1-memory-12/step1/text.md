# 1. Фиксируем состояние памяти до нагрузки

Перед экспериментом нужно знать исходное состояние системы.

Посмотрите:

```bash
free -h
```

Теперь получим точное значение доступной памяти в KiB:

```bash
awk '/^MemAvailable:/ {print $2}' /proc/meminfo
```

Сохраним исходные показатели:

```bash
cd /root/mem12/work

free -h > before_free.txt

AVAILABLE=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
echo "MEM_AVAILABLE_KB=$AVAILABLE" > before_available.txt
```

Проверьте:

```bash
cat before_available.txt
```

Там должна быть одна строка:

```text
MEM_AVAILABLE_KB=<число>
```

Нажмите **CHECK**.
