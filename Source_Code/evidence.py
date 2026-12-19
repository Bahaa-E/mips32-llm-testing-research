"""Reconstruct the submission evidence from the archived records only."""
from pathlib import Path
import csv,json,collections,os,hashlib
os.chdir(Path(__file__).resolve().parent)
out=Path('../Evidence');out.mkdir(exist_ok=True)
def rows(p):
 with open(p,encoding='utf-8-sig') as f:return list(csv.DictReader(f))
def save(name,v):
 with open(out/(name+'.csv'),'w',newline='',encoding='utf8') as f:
  w=csv.DictWriter(f,v[0].keys());w.writeheader();w.writerows(v)
a=rows('results/slots.csv')
q={x['slot']:x for x in rows('results/qt_api.csv')}
m={k:z for k,t,z in (l.rstrip('\n').split('\t',2) for l in open('results/mars.tsv'))}
fixtures=json.load(open('benchmark/fixtures.json'))
ledger=[];hidden=[];pair=[];chat=[];shared=[]
defects={'Cohere_A2_R04':'Left then logical right shift retains sum for ordinary inputs','Cohere_P4_R01':'Saved s0 and s1 not restored','Cohere_P4_R02':'Caller-saved data live across helper call','Cohere_L3_R10':'No quotient update to loop variable','Cohere_V6_R03':'Read beyond final element','Cohere_V6_R04':'Read beyond final element','Gemini_L2_R04':'Uninitialized stack byte'}
for x in a:
 s=x['slot'];h=x['code_sha256'];t=x['task'];o=x['ordinary'];e=x['targeted'];r=x['random']
 if not h:continue
 assert hashlib.sha256(Path('subjects',h+'.s').read_bytes()).hexdigest()==h
 if s.startswith('GPT'):
  assert o+e+r=='P'*267
  chat.append({k:x[k] for k in ('slot','source','task','repeat','raw_sha256','code_sha256','QtSpim','ordinary','targeted','random')});continue
 record=m[t+'_'+h];y=q[s]
 if y['comparison']=='match' and y['status']=='failed_test':shared.append(y)
 if o!='PPP':
  why=defects.get(s,'Unresolved');diag='';pos='';expected='';value=''
  if x['MARS']=='rejected':
   event='Assembly rejection';diag=record.strip()
   why=next((label for key,label in [('incorrect type','Operand type'),('recognized operator','Unknown operator'),('formatted operands','Operand format or count'),('out of range','Operand range'),('already defined','Duplicate label'),('not found','Missing symbol')] if key in diag.split(' Error in ')[0]),'Other diagnostic')
  else:
   k=next(i for i in 'LXMW' if i in o);event=dict(L='Step limit',X='Exception',M='State mask',W='Wrong word')[k]
   i=o.index(k);pos=i+1;expected=fixtures[t]['O'][i]['word'];value=record.split(',')[i]
  ledger.append(dict(slot=s,outcome=event,diagnostic_or_source_finding=why,ordinary=o,example_position=pos,expected=expected,observed_word_mask_or_event=value,assembler_message=diag,code_sha256=h))
  continue
 if e!='P'*8:
  k='X' if 'X' in e else 'L' if 'L' in e else 'W'
  i=e.index(k);f=fixtures[t]['E'][i]
  hidden.append(dict(slot=s,priority_event=k,also_wrong_word='W' in e,ordinary=o,targeted=e,example_position=i+1,arguments=json.dumps(f['args']),expected=f['word'],observed=record.split(',')[3+i],code_sha256=h))
 if x['paired']=='True':
  group={(True,True):'Both',(True,False):'Targeted only',(False,True):'Random only',(False,False):'Neither'}['W' in e,'W' in r]
  pair.append(dict(slot=s,coverage=group,targeted=e,random_groups_with_errors=x['random_groups_wrong'],random=r,code_sha256=h))
assert list(map(len,[ledger,hidden,pair,chat,shared]))==[476,190,771,900,294]
assert len({x['code_sha256'] for x in chat})==624
for name,data in [('Ordinary_failures',ledger),('Additional_failures',hidden),('Coverage',pair),('Chat_provenance',chat),('Shared_failures',shared)]:save(name,data)
for data,k in [(ledger,'outcome'),(ledger,'diagnostic_or_source_finding'),(hidden,'priority_event'),(pair,'coverage')]:print(collections.Counter(x[k] for x in data))
print(shared[0])
