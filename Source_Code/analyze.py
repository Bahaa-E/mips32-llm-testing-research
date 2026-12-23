"""Join archived measurements to the planned slots and recompute comparison tables. No simulators."""
from pathlib import Path
import os,csv,collections,json
os.chdir(Path(__file__).resolve().parent)
def read(n):
 """Read the archived CSV records for the requested source."""
 return list(csv.DictReader(open('results/'+n+'.csv')))
def save(n,a):
 """Write derived rows in their recorded column order."""
 with open('results/'+n+'.csv','w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=a[0]);w.writeheader();w.writerows(a)
import lzma
a=read('primary');fx=json.load(open('benchmark/fixtures.json'))
cases={t:b['O']+b['E']+sum(b['R'],[]) for t,b in fx.items()}
g={x['slot_id']:x for x in csv.DictReader(open('gpt63_slot_level_900.csv'))}
seen=set()
with lzma.open('gpt63.csv.xz','rt') as f:
 for x in csv.DictReader(f):
  k=x['slot_id'];m=g[k];t=x['task'];s=x['suite_type'];i=int(x['rank_in_suite'])-1
  j={'O':0,'E':3,'R':11}[s]+i+8*int(x['draw_index'] or 0)
  assert (k,j) not in seen and 0<=j<267 and t==m['task'] and x['extracted_sha256']==m['extracted_sha256']
  seen.add((k,j));q=cases[t][j]
  assert json.loads(x['args_json'])==q['args'] and int(x['expected_unsigned_word'])==q['word']==int(x['observed_word'])%2**32 and x['abi_mask']=='0' and x['runtime']=='returned'
assert len(seen)==240300
d={};errors=[]
for line in open('results/mars.tsv'):
 id,st,v=line.rstrip().split('\t');t,h=id.split('_')
 if st=='A':
  errors.append(dict(task=t,hash=h,error=v));d[t,h]='A';continue
 def classify(obs,q):
  if obs in ('X','T','L'):return obs
  word,mask=map(int,obs.split())
  return 'M' if mask else ('P' if word%2**32==q['word'] else 'W')
 seq=''.join(classify(obs,q) for obs,q in zip(v.split(','),cases[t],strict=True))
 if h=='control':assert seq=='P'*267,(t,seq)
 d[t,h]=seq
assert sum(h=='control' for t,h in d)==30
save('assembly_errors',errors)
for x in a:
 t=x['task'];h=x['code_sha256']
 if x['config'].startswith('GPT'):
  m=g[x['config'][4:]+'__R%02d__'%int(x['repeat'])+t]
  assert x['raw_sha256']==m['raw_sha256'] and h==m['extracted_sha256'] and m['qtspim_ordinary_pass_abi']=='True'
  x['QtSpim']='ordinary matched';seq='P'*267
 else:
  x['QtSpim']='unmeasured';seq=d[t,h] if h else ''
 x['MARS']='assembled' if len(seq)==267 else ('rejected' if seq else 'no source')
 o,e,r=(seq[:3],seq[3:11],seq[11:]) if len(seq)==267 else ('','','')
 x.update(ordinary=o,targeted=e,random_groups_flagged=sum(r[i:i+8]!='P'*8 for i in range(0,256,8)) if r else '',paired=o=='PPP' and set(e+r)<=set('PW'),random_groups_wrong=sum('W' in r[i:i+8] for i in range(0,256,8)) if r else '',random=r)
save('slots',a)
def summary(k,b):
 """Aggregate counts for one configuration and its eligible pairs."""
 p=[x for x in b if x['paired']]
 return dict(config=k,planned=len(b),assembled=sum(x['MARS']=='assembled' for x in b),available=sum(x['status']!='uncertain' for x in b),nonempty=sum(bool(x['bytes'] and int(x['bytes'])) for x in b),extracted=sum(bool(x['code_sha256']) for x in b),ordinary_pass=sum(x['ordinary']=='PPP' for x in b),all11_pass=sum(x['ordinary']=='PPP' and x['targeted']=='P'*8 for x in b),paired=len(p),target_wrong=sum('W' in x['targeted'] for x in p),random_mean=sum(x['random_groups_wrong'] for x in p)/32)
keys=['GPT_Light','GPT_Medium','GPT_High','Gemini','Cohere','Q4096','Q8192','Qoff']
s=[summary(k,[x for x in a if x['config']==k]) for k in keys]
s.append(summary('All',a));save('summary',s)
save('by_task',[dict(task=t,**summary(k,[x for x in a if x['config']==k and x['task']==t])) for k in keys for t in sorted(set(x['task'] for x in a))])
print(collections.Counter(x['task'] for x in a if x['paired'] and 'W' in x['targeted']))
print(collections.Counter(''.join(sorted(set(x['ordinary']))) for x in a))
import random
rng=random.Random(342)
stats=[]
for key,group in [('Chat',keys[:3]),('API',keys[3:]),('All',keys)]:
 b=[x for x in a if x['paired'] and x['config'] in group]
 c=[]
 for t in sorted(set(x['task'] for x in a)):
  u=[x for x in b if x['task']==t]
  c.append((len(u),sum('W' in x['targeted'] for x in u),sum(x['random_groups_wrong'] for x in u)/32))
 def totals(l):
  """Sum each metric over the selected rows."""
  return list(map(sum,zip(*l)))
 n,e,r=totals(c);delta=[]
 for i in range(10000):
  nn,ee,rr=totals(rng.choices(c,k=30))
  if nn:delta.append(100*(ee-rr)/nn)
 delta.sort()
 stats.append(dict(group=key,n=n,contributing_tasks=sum(x[0]>0 for x in c),target=e,random_mean=r,target_pct=100*e/n,random_pct=100*r/n,gap_pp=100*(e-r)/n,lower=delta[249],upper=delta[9749]))
save('comparison',stats)
import math
b=[x for x in a if x['paired'] and x['config'] in keys[3:]]
def groups(x):
 """Split a random outcome string into 32 ordered groups of eight."""
 return [x['random'][j:j+8] for j in range(0,256,8)]
def detect(s,k):
 """Compute detection probability under sampling without replacement."""
 return 1-math.comb(s.count('P'),k)/math.comb(8,k)
def mixed(x,k):
 """Combine targeted and random detection at a fixed total budget."""
 return 1-(1-detect(x['targeted'],k))*(1-sum(detect(g,8-k) for g in groups(x))/32)
def rate(u):
 """Return the targeted count and mean per random group."""
 return sum('W' in x['targeted'] for x in u),sum(x['random_groups_wrong'] for x in u)/32
mix=[]
for k in range(9):
 v=[mixed(x,k) for x in b]
 mix.append(dict(targeted=k,random=8-k,expected=sum(v),percent=sum(v)*100/len(v)))
save('mixtures',mix)
sub=list({(x['config'],x['task'],x['code_sha256']):x for x in b}.values())
print('unique',len(sub),rate(sub))
for f in [lambda x:'W' in x['targeted'] and not x['random_groups_wrong'],lambda x:'W' not in x['targeted'] and x['random_groups_wrong']==32]:
 print([x['slot'] for x in b if f(x)])
print('all eligible',len(b),sum('W' in x['targeted'] or x['random_groups_wrong']>0 for x in b))
print('missing masks',collections.Counter(''.join(sorted(set(x['targeted']+x['random'])-set('PW'))) for x in a if x['ordinary']=='PPP' and not x['paired']))
print('complete',sum(x['ordinary']+x['targeted']+x['random']=='P'*267 for x in a))
sens=[]
for t in sorted(fx):
 u=[x for x in b if x['task']!=t];e,r=rate(u)
 sens.append(dict(omitted=t,n=len(u),targeted=e,random=r,gap=100*(e-r)/len(u)))
save('omit_task',sens)
print(min(sens,key=lambda x:x['gap']),max(sens,key=lambda x:x['gap']))
for x in a:
 if x['slot'] in ('Q8192_L3_R01','Q8192_R3_R08'):print(x['slot'],x['ordinary'],x['targeted'],x['random'].count('W'))
def stages(x):
 """Classify the first unsuccessful ordinary stage."""
 if not x['code_sha256']:return x['extraction']
 if x['MARS']=='rejected':return 'assembly'
 for k,n in zip('LXMW',['limit','exception','state mask','wrong word']):
  if k in x['ordinary']:return n
 return 'ordinary pass'
save('outcomes',[dict(outcome=k,count=v,example=next(x['slot'] for x in a if stages(x)==k)) for k,v in collections.Counter(stages(x) for x in a).items()])
save('prefix',[dict(budget=n,target=sum('W' in x['targeted'][:n] for x in b),random_mean=sum('W' in x['random'][i:i+n] for x in b for i in range(0,256,8))/32) for n in range(1,9)])
save('families',[summary(k,[x for x in a if x['task'][0]==k and x['config'] in keys[3:]]) for k in 'ALVPR'])
save('coverage',[dict(config=k,full_pass=sum(x['ordinary']+x['targeted']+x['random']=='P'*267 for x in a if x['config']==k),target_any=sum(x['ordinary']=='PPP' and x['targeted']!='P'*8 for x in a if x['config']==k),random_any=sum(x['random_groups_flagged'] for x in a if x['config']==k and x['ordinary']=='PPP')/32) for k in keys])
import qtcheck
import robustness
