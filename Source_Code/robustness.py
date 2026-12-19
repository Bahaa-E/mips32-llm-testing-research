"""Post hoc checks on frozen observations. No generation or simulator calls."""
import os,csv,json,math,statistics as st,random,re,collections
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
def save(name,rows):
 with open('results/'+name+'.csv','w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
a=list(csv.DictReader(open('results/slots.csv')))
fx=json.load(open('benchmark/fixtures.json'));tasks=sorted(fx)
b=[x for x in a if x['paired']=='True' and not x['config'].startswith('GPT')]
C=sorted(set(x['config'] for x in b))
mixed=[];profile=[];clean={};vary=[]
for t in tasks:
 f=fx[t];n=len(set(x['word'] for x in f['O']))
 if n>1:vary.append(t)
 clean[t]=[j for j,g in enumerate(f['R']) if not any(x in f['E'] for x in g)]
 assert clean[t]
 profile.append(dict(task=t,distinct_O=n,O_words=str([x['word'] for x in f['O']]),shared_positions=sum(x in f['E'] for g in f['R'] for x in g),clean_groups=len(clean[t]),eligible=sum(x['task']==t for x in b)))
save('bank',profile)
def miss(s,k):return math.comb(s.count('P'),k)/math.comb(8,k)
for x in b:
 g=[x['random'][i:i+8] for i in range(0,256,8)]
 x['E']=int('W' in x['targeted']);x['R']=int(x['random_groups_wrong'])/32
 x['clean']=st.mean(int('W' in g[i]) for i in clean[x['task']])
 x['mix']=[1-miss(x['targeted'],k)*sum(miss(z,8-k) for z in g)/32 for k in range(9)]
for t in tasks:
 train=[x for x in b if x['task']!=t];test=[x for x in b if x['task']==t]
 k=max(range(9),key=lambda j:sum(x['mix'][j] for x in train))
 mixed.append(dict(task=t,k=k,held_out=len(test),mixed=sum(x['mix'][k] for x in test),target=sum(x['E'] for x in test),random=sum(x['R'] for x in test)))
save('heldout',mixed);print('heldout',collections.Counter(x['k'] for x in mixed),sum(x['mixed'] for x in mixed))
res=[]
def check(name,data=b,ts=tasks,mode='slot',key='R'):
 groups=C if mode=='config' else [None]
 def cell(t,c):
  u=[x for x in data if x['task']==t and (not c or x['config']==c)]
  n=len(u);e=sum(x['E'] for x in u);r=sum(x[key] for x in u)
  return (1,e/n,r/n) if mode=='task' else (n,e,r)
 bank=[[cell(t,c) for t in ts] for c in groups]
 def calc(ii):
  e=r=0
  for table in bank:
   n,l,h=map(sum,zip(*(table[i] for i in ii)))
   e+=l/n;r+=h/n
  return 100*e/len(groups),100*r/len(groups)
 idx=range(len(ts));E,R=calc(idx);rng=random.Random(342)
 z=sorted(l-h for l,h in (calc(rng.choices(idx,k=len(ts))) for i in range(10000)))
 res.append(dict(analysis=name,n=sum(x['task'] in ts for x in data),tasks=len(ts),E_pct=round(E,4),R_pct=round(R,4),gap=round(E-R,4),low=round(z[249],4),high=round(z[9749],4)))
check('Variable O3',ts=vary);check('Constant O3',ts=sorted(set(tasks)-set(vary)));check('Task equal',mode='task');check('Config equal',mode='config');check('Disjoint groups',key='clean')
check('Deduplicated',data=list({(x['config'],x['task'],x['code_sha256']):x for x in b}.values()))
broad=[x.copy() for x in a if x['config'] in C and x['ordinary']=='PPP']
for x in broad:x.update(E=int(x['targeted']!='P'*8),R=int(x['random_groups_flagged'])/32)
check('Any failure',data=broad)
save('robust',res)
arch=[]
for x in a:
 if x['ordinary']+x['targeted']+x['random']!='P'*267:continue
 src=Path('subjects/'+x['code_sha256']+'.s').read_text()
 lines=[re.sub(r'^(?:[\w.$]+:\s*)+','',s.split('#')[0].strip()).lower() for s in src.splitlines()]
 ops=[s.split()[0] for s in lines if s and not s.startswith('.')]
 arch.append(dict(slot=x['slot'],config=x['config'],task=x['task'],digest=x['code_sha256'],statements=len(ops),nops=ops.count('nop'),lw_sw=sum(o in ['lw','sw'] for o in ops),transfer=sum(o in ('j','jr','jal','jalr') or o.startswith('b') for o in ops),reg_spellings=len(set(re.findall(r'\$\w+',' '.join(lines))))))
save('static',arch)
summary=[]
for k in sorted(set(x['config'] for x in arch)):
 u=[x for x in arch if x['config']==k]
 summary.append(dict(config=k,full=len(u),unique=len(set(x['digest'] for x in u)),**{j:round(st.mean(x[j] for x in u),3) for j in list(u[0])[4:]}))
save('structure',summary)
