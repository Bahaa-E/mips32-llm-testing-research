"""Second calculation, written separately from the stored Python reference."""
M=0xffffffff
def expected(t,q):
 a=q[0]
 if t=='A1':
  s=a+q[1]
  return ((1<<31)-1 if s>=(1<<31) else -(1<<31) if s<-(1<<31) else s)
 if t=='A2':return (a&q[1])+((a^q[1])>>1)
 if t=='A3':return (a%2**32>q[1]%2**32)-(a%2**32<q[1]%2**32)
 if t=='A4':return max(q)-min(q)
 if t=='A5':
  bits=f'{a&M:032b}';k=q[1];return int(bits[k:]+bits[:k],2)
 if t=='A6':return (a%2048)-(2048 if a&2048 else 0)
 if t=='R1':return sum(((a>>i)&1)<<(31-i) for i in range(32))
 if t=='R2':return int(((a+q[1])&M)<(a&M))
 if t=='L1':return sum((a>>i)&1 for i in range(32))
 if t=='L2':return next((i for i in range(32) if a&(1<<i)),32)
 if t=='L3':return 1+sum(abs(a)>=10**i for i in range(1,11))
 if t=='L4':
  x,y=map(abs,q)
  while y:x,y=y,x%y
  return x
 if t=='L5':return next(i for i in range(32) if 2**i>=a)
 if t=='L6':
  v=abs(a);s=0;sign=1
  while v:v,d=divmod(v,10);s+=sign*d;sign=-sign
  return s
 if t=='P1':return sorted(q)[1]
 if t=='P2':return sum(q)-min(q)-max(q)
 if t=='P5':return next(((x>y)-(x<y) for x,y in zip(*q) if x!=y),0)
 if t=='R5':return len(a)-sum(x!=y for x,y in zip(*q))
 if t in ('V4','R3'):
  best=0;length=0;previous=None
  for x in a:
   length=length+1 if previous is not None and (x==previous if t=='V4' else previous<x) else 1
   best=max(best,length);previous=x
  return best
 if t=='V6':
  best=end=0
  for x in a:end=max(0,end+x);best=max(best,end)
  return best
 if t=='R6':
  best=0;peak=-1000
  for x in a:best=max(best,peak-x);peak=max(peak,x)
  return best
 if t=='R4':return sum((x<0<y or x>0>y) for x,y in zip(a,a[1:]))
 if t=='V2':return int(a==sorted(a))
 if t=='V3':return sum(y>x for x,y in zip(a,a[1:]))
 if t=='V5':return sum(x not in a[:i] for i,x in enumerate(a))
 if t=='P6':return sum(sum(a[i:]) for i in range(len(a)))
 total=0
 for x in a:
  if t=='V1':total+=x
  elif t=='P3':total+= x if x>=0 else -x
  elif t=='P4':total+=max(0,x)
  else:raise KeyError(t)
 return total
