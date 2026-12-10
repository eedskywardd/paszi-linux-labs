# 1. Страница памяти и её размер

Операционная система управляет виртуальной памятью блоками — **страницами**.

Узнать размер страницы в текущей системе можно командой:

```bash
getconf PAGESIZE
```

На большинстве современных Linux-систем вы увидите:

```text
4096
```

Это означает 4096 байт, то есть 4 KiB.

## Сколько страниц помещается в 1 MiB?

1 MiB = 1 048 576 байт.

Можно вычислить:

```bash
PAGE_SIZE=$(getconf PAGESIZE)
echo $((1048576 / PAGE_SIZE))
```

При размере страницы 4096 байт получится:

```text
256
```

Сохраните:

```bash
cd /root/mem11/work

getconf PAGESIZE > page_size.txt

PAGE_SIZE=$(getconf PAGESIZE)
echo "PAGES_PER_MIB=$((1048576 / PAGE_SIZE))" > pages_per_mib.txt
```

Проверьте:

```bash
cat page_size.txt
cat pages_per_mib.txt
```

Нажмите **CHECK**.
