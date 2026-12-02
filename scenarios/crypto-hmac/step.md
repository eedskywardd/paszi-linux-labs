# Расследование
```bash
cd ~/crypto-lab
cat inbox.log
python3 lab.py verify | tee verified.txt
python3 lab.py replay | tee replay.txt
```
Определите строки с неверным HMAC и повтором. Исследуйте слабый учебный ключ:
```bash
python3 lab.py weak | tee weak.txt
openssl rand -hex 32 > new.key
```
Создайте policy.txt с записью replay=reject через nano. Проведите ретест:
```bash
python3 lab.py retest | tee retest.txt
check
```
Объясните, почему HMAC не шифрует данные. Защита от повторов моделируется готовым сервером.