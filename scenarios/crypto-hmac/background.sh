#!/bin/bash
set -e
mkdir -p "$HOME/crypto-lab"
cd "$HOME/crypto-lab"
cat > lab.py <<'PY'
import hashlib,hmac,secrets,pathlib,sys,re
P=pathlib.Path
D=['password','qwerty','dragon123','admin123','summer2024','welcome']
def mac(m,k):return hmac.new(k.encode(),m.encode(),hashlib.sha256).hexdigest()
def line(m,k):return m+'|'+mac(m,k)
def records():return P('inbox.log').read_text().splitlines()
def split(s):return s.rsplit('|',1)
def key():return P('shared.key').read_text().strip()
def valid(s,k):
 m,t=split(s);return hmac.compare_digest(mac(m,k),t)
def replay(s,seen):
 m,t=split(s); ts,u,c=m.split('|'); ts=int(ts)
 if ts<=seen.get(u,-1):return True
 seen[u]=ts;return False
if __name__=='__main__':
 cmd=sys.argv[1]
 if cmd=='init':
  k=secrets.choice(D); P('shared.key').write_text(k); P('dict.txt').write_text('\n'.join(D)+'\n')
  a=line('1700000010|ivanov|status',k); b=line('1700000045|ivanov|backup start',k)
  r=[a,b,line('1700000090|petrov|status',k),line('1700000120|petrov|restart web',k),line('1700000150|ivanov|list logs',k).replace('list logs','delete logs'),line('1700000200|ivanov|backup stop',k),b,line('1700000260|petrov|status','wrong-demo-key')];P('inbox.log').write_text('\n'.join(r)+'\n')
 elif cmd=='verify':
  for i,s in enumerate(records(),1):print(i,'OK' if valid(s,key()) else 'FAIL')
 elif cmd=='replay':
  seen={}
  for i,s in enumerate(records(),1):
   if valid(s,key()) and replay(s,seen):print(i,'REPLAY')
 elif cmd=='weak':
  m,t=split(records()[0]); print(next((k for k in P('dict.txt').read_text().splitlines() if mac(m,k)==t),'NOT FOUND'))
 elif cmd=='retest':
  k=P('new.key').read_text().strip(); policy=P('policy.txt').read_text(); reject=bool(re.search(r'replay\s*=\s*reject',policy,re.I)); seen={}
  a=line('1700000300|ivanov|status',k)
  for name,s in [('normal',a),('tampered',a.replace('status','other')),('old-key',line('1700000400|ivanov|status',key())),('replay',a)]:
   ok=valid(s,k) and (not reject or not replay(s,seen));print(name,'ACCEPT' if ok else 'REJECT')
PY
python3 lab.py init
cat > /usr/local/bin/check <<'PY'
#!/usr/bin/env python3
import pathlib,os,re,sys
os.chdir(pathlib.Path.home()/'crypto-lab');sys.path.insert(0,os.getcwd())
import lab
def read(n):
 try:return pathlib.Path(n).read_text(encoding='utf-8-sig').strip()
 except OSError:return ''
def pairs(n):return {tuple(x.lower().split()) for x in read(n).splitlines() if x.strip()}
expected={(str(i),'ok' if lab.valid(s,lab.key()) else 'fail') for i,s in enumerate(lab.records(),1)}
k=read('new.key'); rows=[('Проверка всех HMAC',expected<=pairs('verified.txt')),('Обнаружение повтора',('7','replay') in pairs('replay.txt')),('Слабый учебный ключ',read('weak.txt')==lab.key()),('Новый ключ: 32 байта в HEX',bool(re.fullmatch('[a-fA-F0-9]{64}',k))),('Политика повторов',bool(re.search(r'^\s*replay\s*=\s*reject\s*$',read('policy.txt'),re.I|re.M))),('Ретест',{('normal','accept'),('tampered','reject'),('old-key','reject'),('replay','reject')}<=pairs('retest.txt'))]
for label,ok in rows: print(('[PASS] ' if ok else '[FAIL] ')+label)
n=sum(bool(ok) for _,ok in rows);print(f'RESULT: {"PASS" if n==len(rows) else "RETRY"} — {n}/{len(rows)}')
raise SystemExit(n!=len(rows))
PY
chmod +x /usr/local/bin/check
echo READY
