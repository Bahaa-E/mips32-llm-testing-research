"""Build proposed input manifest. All arrays as JSON arguments, signed 32-bit scalar encoding."""
from pathlib import Path
import hashlib,json,random,itertools
from core import calc as core
from second import expected as other
p=Path(__file__).parent
lo=-2**31;hi=2**31-1
def ref(t,q):
 if t[0]!='R':return core(t,q)
 if t in ['R1','R2']:
  assert len(q)==(1 if t=='R1' else 2) and all(type(x)==int and lo<=x<=hi for x in q)
 else:
  assert len(q)==(2 if t=='R5' else 1) and all(type(a)==list and len(a)<=16 and all(type(x)==int and lo<=x<=hi for x in a) for a in q)
 if t=='R1':return int(f'{q[0]&0xffffffff:032b}'[::-1],2)
 if t=='R2':return ((q[0]&0xffffffff)+(q[1]&0xffffffff))>>32
 a=q[0]
 if t=='R3':return max([0]+[j-i for i in range(len(a)) for j in range(i+1,len(a)+1) if all(a[k]<a[k+1] for k in range(i,j-1))])
 if t=='R4':return sum(x*y<0 for x,y in zip(a,a[1:]))
 if t=='R5':
  assert len(a)==len(q[1])
  return sum(x==y for x,y in zip(*q))
 assert t=='R6' and all(-1000<=v<=1000 for v in a)
 return max([0]+[x-y for i,x in enumerate(a) for y in a[i+1:]])
single={'A6':[0,2047,2048,4095,4096,-1,lo,hi],'L1':[0,-1,1,lo,hi,0x55555555,-1431655766,65536],'L2':[0,1,2,lo,-1,65536,hi,1<<30],'L3':[0,9,10,99,100,-10,lo,hi],'L5':[1,2,3,4,7,8,9,hi],'L6':[0,1,-1,10,101,1000,lo,hi],'R1':[0,1,lo,hi,-1,0x55555555,-1431655766,1<<16]}
pairs={'A1':[(hi,1),(lo,-1),(hi,0),(lo,0),(hi,-1),(lo,1),(hi,lo),(0,0)],'A2':[(hi,hi),(lo,lo),(lo,hi),(-1,0),(1,0),(-3,-2),(hi,hi-1),(lo,lo+1)],'A3':[(0,-1),(-1,0),(lo,hi),(hi,lo),(0,0),(-1,-1),(lo,lo),(-2,-1)],'A4':[(lo,hi),(hi,lo),(0,0),(lo,0),(hi,0),(-1,-1),(-1,0),(hi,hi-1)],'A5':[(1,0),(1,31),(lo,1),(-1,31),(0,0),(0,31),(hi,1),(-2,31)],'L4':[(0,0),(lo,0),(0,lo),(-7,7),(hi,1),(1,hi),(lo,-2),(8,4)],'R2':[(-1,1),(-1,0),(0,-1),(lo,lo),(hi,hi),(hi,1),(0,0),(-1,-1)]}
arrays={'V1':[[],[0],[hi,1],[lo,-1],[hi,lo],[0]*16,[hi]*16,[-1,1]*8],
'V2':[[],[0],[1,1],[1,0],[lo,hi],[hi,lo],[0]*15+[-1],list(range(16))],
'V3':[[],[0],[1,1],[1,0],[0,1],[lo,hi],[hi,lo],[0]*15+[1]],
'V4':[[],[0],[1,1],[1,2],[1,1,2,2],[1,2,2],[7]*16,list(range(16))],
'V5':[[],[0],[1,1],[1,2],[1,2,1],[lo,hi,lo],[4]*16,list(range(16))],
'V6':[[],[0],[-1],[1000],[-1000]*16,[1000]*16,[-2,3,-1,4],[4,-8,2,6]],
'P3':[[],[0],[lo],[hi],[lo,lo],[-1,1],[7]*16,[lo,hi,1]],
'P4':[[],[0],[-1],[hi],[hi,1],[lo,hi],[-1]*15+[1],[hi]*16],
'P6':[[],[0],[lo],[hi],[hi,hi],[0,hi],[1,0],[1]*16],
'R3':[[],[0],[1,1],[1,0],[1,2],[2,1,2,3],list(range(16)),[3]*16],
'R4':[[],[0],[-1,1],[1,-1],[-1,0,1],[lo,hi],[1,1],[-1,1]*8],
'R6':[[],[0],[1,2],[2,1],[1,1],[1000,-1000],[-1000,1000],[2,9,0,-4]]}
double=[ [[],[]],[[0],[0]],[[0],[1]],[[lo],[hi]],[[hi],[lo]],[[1,1],[1,0]],[[0]*16,[0]*16],[[0]*15+[1],[0]*16]]
triple={'P1':[(0,0,0),(1,0,0),(-1,0,0),(lo,lo,hi),(hi,lo,hi),(0,lo,hi),(lo,hi,hi),(hi,lo,lo)],'P2':[(0,0,0),(lo,hi,lo),(hi,lo,hi),(lo,0,hi),(hi,0,lo),(-1,-1,1),(1,-1,-1),(0,1,0)]}
tasks=[g+str(i) for g in 'ALVPR' for i in range(1,7)]
def suites(t):
 if t in single:return [[13],[25],[37]],[[v] for v in single[t]]
 if t in pairs:return [[13,5],[21,4],[30,7]],[list(v) for v in pairs[t]]
 if t in triple:return [[4,2,11],[9,3,6],[5,1,9]],[list(x) for x in triple[t]]
 if t in ('P5','R5'):return [[[2,3],[2,4]],[[3,4,2],[1,4,2]],[[4,7,6],[4,7,6]]],double
 return [[[2,-3,5,4]],[[5,5,7]],[[9,2,6,5,1]]],[[v] for v in arrays[t]]
def draw(t,r):
 word=lambda:r.randint(lo,hi)
 if t in single:return [r.randint(1,hi) if t=='L5' else word()]
 if t in pairs:return [word(),r.randint(0,31) if t=='A5' else word()]
 if t in triple:
  a,b,c=[word() for _ in range(3)]
  return [a,*sorted([b,c])] if t=='P1' else [a,b,c]
 n=r.randrange(17)
 element=(lambda:r.randint(-1000,1000)) if t in ('V6','R6') else word
 return [[element() for _ in range(n)] for _ in range(2 if t in ('P5','R5') else 1)]
def build():
 out={}; checks=0
 for t in tasks:
  ordinary,edge=suites(t); assert len(set(map(str,ordinary+edge)))==11,t
  def case(q):
   a,b=ref(t,q),other(t,q)
   assert (a-b)%2**32==0,(t,q,a,b)
   return dict(args=q,word=a&0xffffffff)
  repeats=[]
  for b in range(32):
   rng=random.Random(int.from_bytes(hashlib.sha256(f'MIPS-v1|{t}|{b}'.encode()).digest(),'big'))
   seen=set(map(str,ordinary));s=[]
   while len(s)<8:
    q=draw(t,rng)
    if str(q) in seen:continue
    seen.add(str(q));s.append(case(q))
   repeats.append(s)
  out[t]={'O':list(map(case,ordinary)),'E':list(map(case,edge)),'R':repeats}
  checks+=267
 (p/'fixtures.json').write_text(json.dumps(out,separators=(',',':')),'utf-8')
 print('cross-implementation case occurrences',checks)
if __name__=='__main__':build()
