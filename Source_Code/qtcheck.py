"""Rebuild ordinary-case comparisons from captured QtSpim output, without rerunning either simulator."""
import zipfile,json,hashlib,csv,io,ast,collections,os,sys,re
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
def sha(v):return hashlib.sha256(v).hexdigest()
z=zipfile.ZipFile('QtSpim_Results.zip');k=zipfile.ZipFile('QtSpim_API_Check.zip')
assert not z.testzip() and not k.testzip() and z.read('index.json')==k.read('index.json')
sums={n:h for h,n in (s.split(None,1) for s in z.read('SHA256SUMS.txt').decode().splitlines())}
assert len(sums)==len(z.namelist())-1==2567 and all(sha(z.read(n))==h for n,h in sums.items())
def read(n):return list(csv.DictReader(io.StringIO(z.read(n).decode('utf-8-sig'))))
def save(n,rows):
 with open('results/'+n+'.csv','w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
a=list(csv.DictReader(open('results/slots.csv')))
api={r['slot']:r for r in a if not r['config'].startswith('GPT') and r['code_sha256']}
fx=json.load(open('benchmark/fixtures.json'))
mars={key:(s.split(',')[:3] if st=='OK' else ['assembly rejected']) for key,st,s in csv.reader(open('results/mars.tsv'),delimiter='\t')}
reported=read('QtSpim_results.csv');given={(r['file'],r['slot']):r for r in reported}
assert len(given)==len(reported)==1377
rows=[];ctrl=[];used=set();exes=set()
for x in json.loads(z.read('index.json')):
 n=x['name'];h=x['hash'];t=x['task'];c=h=='control'
 src=k.read(('controls/' if c else 'programs/')+n+'.s')
 body=Path('benchmark/'+t+'.s' if c else 'subjects/'+h+'.s').read_bytes()
 assert (c or sha(body)==h) and src.endswith(body.replace(b'\r\n',b'\n').rstrip(b'\r\n')+b'\n')
 meta=json.loads(z.read('raw/'+n+'.meta.json'));exes.add(meta['qtspim_sha256'])
 assert meta['source_sha256']==sha(src)==x['wrapped'] and n not in used
 used.add(n)
 expected=[q['word'] for q in fx[t]['O']];m=mars[t+'_'+h]
 assert expected==x['expected'] and m==x['mars']
 out=z.read('raw/'+n+'.console.txt').decode('utf-8-sig').strip().splitlines()
 status=next((j for j in ('parse_error','runtime_error','timed_out') if meta[j]),None)
 v=[];cmp='uncompared'
 if not status:
  assert meta['ran_invoked'] and not meta['dialogs_count'] and len(out)==3 and all(re.fullmatch(r'-?\d+\s+[0-7]',s.strip()) for s in out)
  v=[[int(s.split()[0])%2**32,int(s.split()[1])] for s in out]
  status='pass' if v==[[w,0] for w in expected] else 'failed_test'
  if len(m)==3 and all(re.fullmatch(r'-?\d+ [0-7]',s) for s in m):
   cmp='match' if v==[[int(s.split()[0])%2**32,int(s.split()[1])] for s in m] else 'difference'
 for slot in x['slots'] or ['control']:
  r=given[n,slot]
  assert (status,cmp,h)==(r['status'],r['comparison'],r['source_hash']) and ast.literal_eval(r['qt_word_mask'])==v
  row=dict(slot=slot,file=n,status=status,comparison=cmp,QtSpim=str(v),MARS=str(m),expected=str(expected),hash=h)
  if c:
   assert status=='pass' and cmp=='match';ctrl.append(row)
  else:
   assert api[slot]['code_sha256']==h and api[slot]['task']==t
   api[slot]['QtSpim']=status;rows.append(row)
assert len(used)==1278 and len(exes)==1 and len(ctrl)==30 and len(api)==len(rows)==len({r['slot'] for r in rows})==1347
summary=[]
for model in ['Cohere','Gemini','Q4096','Q8192','Qoff','Total']:
 b=[r for r in rows if model=='Total' or api[r['slot']]['config']==model]
 summary.append(dict(model=model,slots=len(b),**{s:sum(s in (r['status'],r['comparison']) for r in b) for s in 'pass failed_test parse_error runtime_error timed_out match difference uncompared'.split()}))
assert list(summary[-1].values())[1:]==[1347,851,307,117,49,23,1137,7,203]
for r in a:
 if not r['code_sha256']:r['QtSpim']='no source'
save('slots',a);save('qt_api',rows);save('qt_summary',summary);save('qt_controls',ctrl);save('qt_differences',[r for r in rows if r['comparison']=='difference'])
print(summary[-1]);print(collections.Counter((r['status'],r['comparison']) for r in rows))
