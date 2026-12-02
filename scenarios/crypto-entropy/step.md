# Исследование случайности
Выполните:
```bash
cd ~/crypto-lab
RANDOM=42; echo $RANDOM $RANDOM $RANDOM > random1.txt
RANDOM=42; echo $RANDOM $RANDOM $RANDOM > random2.txt
cat random1.txt random2.txt
openssl rand -hex 16 > hex.txt
openssl rand -base64 12 > base64.txt
shuf -r -n 4 words.txt | paste -sd ' ' > phrase.txt
cat hex.txt base64.txt phrase.txt
```
Рассчитайте энтропию: 16 и 12 байтов по 8 бит; четыре независимых слова из 4096 вариантов. Создайте nano entropy.txt: hex=X, base64=X, phrase=X на отдельных строках, вместо X свои числа. Ctrl+O, Enter, Ctrl+X.
```bash
cat passwords.txt
python3 entropy.py | tee estimates.txt
check
```
Почему формальная оценка не гарантирует стойкость?