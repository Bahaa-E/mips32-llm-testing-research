import csv,io,zipfile,json,re,hashlib,sys,collections,os
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
sys.path.insert(0,'benchmark')
from extract import extract
def sha(b):return hashlib.sha256(b).hexdigest()
def read(z,n):return csv.DictReader(io.StringIO(z.read(n).decode('utf-8-sig')))
def save(name,a):
 with open('results/'+name+'.csv','w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=a[0]);w.writeheader();w.writerows(a)
inputs=Path('inputs')
cards={m[1]:m[2].strip() for m in re.finditer(r'\[(\w\d)\]\n([^\n]+)',next(inputs.glob('*.txt')).read_text())}
assert len(cards)==30
a=[];subjects={}
def add(k,t,i,n,b,status,reason,tok='',rt=''):
 kind,strict,code=extract(b,'stop' if reason=='saved' else reason)
 if status=='uncertain':kind='uncertain'
 if code:
  subjects[sha(code)]=code
 a.append(dict(slot=f'{k}_{t}_R{i:02}',config=k,task=t,repeat=i,source=n,status=status,finish=reason,bytes=len(b) if status!='uncertain' else '',raw_sha256=sha(b) if status!='uncertain' else '',extraction=kind,plain_probe=strict,code_sha256=sha(code) if code else '',tokens=tok,reasoning=rt))
z=zipfile.ZipFile(next(inputs.glob('GPT*')))
assert z.testzip()==None
for n in z.namelist():
 zz=zipfile.ZipFile(io.BytesIO(z.read(n)));assert not zz.testzip()
 for r in read(zz,'manifest.csv'):
  t=r['task_id'];b=zz.read(r['filename']);assert r['status']=='saved' and (not r['sha256'] or sha(b)==r['sha256'].lower()),(n,r)
  add('GPT_'+n.split('/')[0],t,int(n.split('_R')[-1][:-4]),n,b,'saved','saved')
for f in inputs.glob('MIPS*.zip'):
 z=zipfile.ZipFile(f);assert not z.testzip()
 for x in z.read('SHA256SUMS.txt').decode().splitlines():
  d,n=x.split(None,1);assert sha(z.read(n))==d
 for p in json.loads(z.read('prompts.json')):assert cards[p['task']]==p['prompt'].strip(),p['task']
 for r in read(z,'manifest.csv'):
  k=dict(M1='Gemini',M2='Cohere',M3='Q4096',M3_8192='Q8192',M3_NOTHINK_8192='Qoff')[r['model_key']]
  b=b''
  if r['status']=='received':
   b=z.read('raw/'+r['slot_id']+'.txt');assert sha(b)==r['raw_sha256'] and r['requested_model']==r['returned_model']
  else:assert r['status']=='uncertain'
  add(k,r['task'],int(r['repeat']),r['slot_id'],b,r['status'],r['finish_reason'],r['completion_tokens'],r.get('reasoning_tokens',''))
assert len(a)==len(set(r['slot'] for r in a))==2400 and all(sum(r['config']==k and r['task']==t for r in a)==10 for t in cards for k in set(r['config'] for r in a))
save('primary',sorted(a,key=lambda r:r['slot']))
print(collections.Counter((r['config'],r['extraction']) for r in a),len(subjects))
Path('subjects').mkdir(exist_ok=True)
for h,b in subjects.items():Path('subjects/'+h+'.s').write_bytes(b)
