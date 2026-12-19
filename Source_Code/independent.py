"""Check selected MARS Java API observations in fresh command-line processes."""
import sys,csv,subprocess,concurrent.futures,json,hashlib,os
from pathlib import Path
jar=Path(sys.argv[1]).resolve()
assert hashlib.sha256(jar.read_bytes()).hexdigest()=='ac340b676ba2b62246b9df77e62f81ad4447bcfd329ab539716bcd09950b7096'
os.chdir(Path(__file__).resolve().parent)
sys.path.insert(0,'benchmark')
from harness import source,flat
import tempfile
fx=json.load(open('benchmark/fixtures.json'))
obs={}
for s in open('results/mars.tsv'):
 k,st,v=s.rstrip().split('\t')
 if st=='OK':obs[k]=v.split(',')
a=list(csv.DictReader(open('results/slots.csv')))
jobs=[]
for t in sorted(fx):
 for k in ('Gemini','Cohere','Q4096','Q8192','Qoff'):
  b=[x for x in a if x['config']==k and x['task']==t and x['MARS']=='assembled']
  if not b:continue
  x=b[0];js=[0,3,11]
  if t=='R3' and k=='Q8192':x=next(x for x in b if x['repeat']=='8');js.append(x['random'].index('W')+11)
  for i in js:jobs.append((x,i))
def run(job):
 x,i=job;t=x['task'];h=x['code_sha256'];q=fx[t];y=(q['O']+q['E']+sum(q['R'],[]))[i];expected=obs[t+'_'+h][i]
 with tempfile.TemporaryDirectory() as temp:
  f=Path(temp)/'test.s';f.write_text(source(t,Path('subjects/'+h+'.s').read_text()))
  a=subprocess.run(['java','-XX:ActiveProcessorCount=1','-Xmx128m','-Djava.awt.headless=true','-jar',str(jar),'nc','sm','ae2','se3','8192',str(f)],text=True,capture_output=True,timeout=25,input='1\n'+'\n'.join(map(str,flat(t,y['args'])))+'\n')
  r=a.stdout.strip().splitlines()[-1] if a.stdout.strip() else ''
  v='X' if a.returncode==3 else 'L' if 'maximum step' in r.lower() else r
  return [x['slot'],i+1,expected,v,v==expected]
with concurrent.futures.ThreadPoolExecutor(6) as pool:
 with open('results/cli.csv','w',newline='') as f:
  w=csv.writer(f);w.writerow(['slot','position','java_api','cli','match']);w.writerows(pool.map(run,jobs))
