"""Replay archived assembly with a supplied MARS JAR and compare recorded outcomes."""
import os,sys,hashlib,json,csv,subprocess,concurrent.futures,re
from pathlib import Path
jar=Path(sys.argv[1]).resolve()
assert hashlib.sha256(jar.read_bytes()).hexdigest()=='ac340b676ba2b62246b9df77e62f81ad4447bcfd329ab539716bcd09950b7096'
os.chdir(Path(__file__).resolve().parent)
sys.path.insert(0,'benchmark')
from harness import source,flat
fx=json.load(open('benchmark/fixtures.json'))
w=Path('work');w.mkdir(exist_ok=True)
for t,d in fx.items():
 cases=d['O']+d['E']+sum(d['R'],[])
 (w/(t+'.in')).write_text(''.join('1 '+' '.join(map(str,flat(t,x['args'])))+'\n' for x in cases))
jobs=[(t,'control') for t in fx]+sorted({(x['task'],x['code_sha256']) for x in csv.DictReader(open('results/primary.csv')) if x['code_sha256'] and not x['config'].startswith('GPT')})
for t,h in jobs:
 body=Path('benchmark/'+t+'.s' if h=='control' else 'subjects/'+h+'.s').read_text()
 assert not re.search(r'(?i)\b(syscall|break)\b|\.(include|incbin|macro)\b',re.sub('#.*','',body))
 (w/(t+'_'+h+'.s')).write_text(source(t,body))
def run(i):
 """Run a replay job against the supplied MARS installation."""
 f=w/str(i);f.write_text(''.join(t+'_'+h+' '+t+'\n' for t,h in jobs[i::5]))
 with open(str(f)+'.log','w') as out:
  subprocess.run(['java','-Xmx320m','-XX:ActiveProcessorCount=1','-XX:+DisableExplicitGC','-Djava.awt.headless=true','-cp',str(jar),'Replay.java',str(f)],stdout=out,check=True)
with concurrent.futures.ThreadPoolExecutor(5) as pool:list(pool.map(run,range(5)))
lines=sorted(s for i in range(5) for s in (w/(str(i)+'.log')).read_text().splitlines() if '\t' in s)
assert {s.split('\t')[0] for s in lines}=={t+'_'+h for t,h in jobs} and len(lines)==len(jobs)
Path('results/mars.tsv').write_text('\n'.join(lines)+'\n')
