#!/bin/bash
set -e
mkdir -p "$HOME/crypto-lab"
cd "$HOME/crypto-lab"
python3 - <<'PY'
from itertools import product
from pathlib import Path
Path('words.txt').write_text('\n'.join(''.join(x) for x in product('b d f g k l m n p r s t v z ch sh'.split(),'aeou','b d f g k l m n p r s t v z ch sh'.split(),'aeou'))+'\n')
Path('passwords.txt').write_text('qwerty\n1234567890\nP@ssw0rd\nSummer2024!\nk7Gp2xQw9Zr4\n')
PY
cat > entropy.py <<'PY'
import math
for s in open('passwords.txt'):
 s=s.strip(); n=sum(v for test,v in [(any(c.islower() for c in s),26),(any(c.isupper() for c in s),26),(any(c.isdigit() for c in s),10),(any(not c.isalnum() for c in s),32)] if test)
 h=len(s)*math.log2(n); print(f'{s} {h:.1f} {2**h/1e10:.3g}')
PY
cat > /usr/local/bin/check <<'PY'
#!/usr/bin/env python3
import pathlib,re,base64,os
os.chdir(pathlib.Path.home()/'crypto-lab')
def read(n):
 try:return pathlib.Path(n).read_text(encoding='utf-8-sig').strip()
 except OSError:return ''
def b64():
 try:return len(base64.b64decode(''.join(read('base64.txt').split()),validate=True))==12
 except Exception:return False
words=read('phrase.txt').split(); dictionary=set(read('words.txt').split())
vals={k.lower():float(v.replace(',','.')) for k,v in re.findall(r'(hex|base64|phrase)\s*[:=]\s*(\d+(?:[.,]\d+)?)',read('entropy.txt'),re.I)}
rows=[('RANDOM: две одинаковые последовательности',bool(read('random1.txt')) and read('random1.txt').split()==read('random2.txt').split() and len(read('random1.txt').split())==3),('HEX: 32 символа',bool(re.fullmatch('[0-9a-fA-F]{32}',read('hex.txt')))),('Base64: 12 байтов',b64()),('Фраза: четыре слова',len(words)==4 and all(w in dictionary for w in words)),('Энтропия: три расчёта',all(abs(vals.get(k,-999)-v)<=0.5 for k,v in [('hex',128),('base64',96),('phrase',48)])),('Оценки пяти паролей',all(s in read('estimates.txt').split() for s in read('passwords.txt').split()))]
for label,ok in rows: print(('[PASS] ' if ok else '[FAIL] ')+label)
n=sum(bool(ok) for _,ok in rows);print(f'RESULT: {"PASS" if n==len(rows) else "RETRY"} — {n}/{len(rows)}')
raise SystemExit(n!=len(rows))
PY
chmod +x /usr/local/bin/check
echo READY
