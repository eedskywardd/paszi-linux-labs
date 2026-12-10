# 4. Page fault: счётчики ядра

Когда процесс обращается к виртуальной странице, а нужного отображения ещё нет в его таблицах памяти, возникает **page fault**.

Это не обязательно ошибка программы.

Есть два важных случая:

- **minor page fault** — нужные данные можно получить без чтения с диска;
- **major page fault** — для получения страницы требуется ввод-вывод, например чтение данных с накопителя.

Linux ведёт общие счётчики в:

```text
/proc/vmstat
```

Посмотрите:

```bash
grep -E '^(pgfault|pgmajfault) ' /proc/vmstat
```

- `pgfault` — общее число page fault;
- `pgmajfault` — число major page fault.

Сохраните текущие значения:

```bash
cd /root/mem11/work
grep -E '^(pgfault|pgmajfault) ' /proc/vmstat > faults_before.txt
```

Проверьте:

```bash
cat faults_before.txt
```

Нажмите **CHECK**.
