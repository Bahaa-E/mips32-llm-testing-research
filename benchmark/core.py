"""Draft executable contracts. ARGS is a JSON list; array/scalar conventions in CONTRACTS.md.
Returns a Python integer. The harness compares result & 0xffffffff to the returned MIPS word.
All input validation precedes evaluation. Pilot tasks and outputs are excluded.
"""
from itertools import groupby
from math import gcd
MASK=2**32-1
MIN=-2**31
MAX=2**31-1
def valid_word(x):
    return type(x) is int and MIN<=x<=MAX
def s32(x):
    return (x+2**31)%2**32-2**31
def calc(task,args):
    if task not in {f'{g}{i}' for g in 'ALVP' for i in range(1,7)} or type(args) is not list:
        raise ValueError('unknown task or non-list arguments')
    array_task=task.startswith('V') or task in ('P3','P4','P5','P6')
    if array_task:
        if len(args)!=(2 if task=='P5' else 1):raise ValueError('array arity')
        for a in args:
            if type(a) is not list or len(a)>16 or not all(valid_word(v) for v in a):raise ValueError('array domain')
        a=args[0]
        if task=='P5' and len(a)!=len(args[1]):raise ValueError('unequal lengths')
        if task=='V6' and not all(-1000<=v<=1000 for v in a):raise ValueError('V6 domain')
        if task=='V1':return s32(sum(a))
        if task=='V2':return int(all(a[i]<=a[i+1] for i in range(len(a)-1)))
        if task=='V3':return sum(a[i]<a[i+1] for i in range(len(a)-1))
        if task=='V4':return max((sum(1 for _ in g) for _,g in groupby(a)),default=0)
        if task=='V5':return len(set(a))
        if task=='V6':return max([0]+[sum(a[i:j]) for i in range(len(a)) for j in range(i+1,len(a)+1)])
        if task=='P3':return s32(sum(map(abs,a)))
        if task=='P4':return s32(sum(v for v in a if v>0))
        if task=='P5':return int(a>args[1])-int(a<args[1])
        return s32(sum(i*v for i,v in enumerate(a,1)))
    arity=3 if task in ('P1','P2') else 2 if task in ('A1','A2','A3','A4','A5','L4') else 1
    if len(args)!=arity or not all(valid_word(v) for v in args):raise ValueError('scalar signature')
    x=args[0];u=x&MASK
    if task=='P1':
        _,lo,hi=args
        if lo>hi:raise ValueError('unordered interval')
        return min(hi,max(lo,x))
    if task=='P2':return sorted(args)[1]
    if task=='A1':return min(MAX,max(MIN,sum(args)))
    if task=='A2':return sum(args)//2
    if task=='A3':
        v=args[1]&MASK
        return int(u>v)-int(u<v)
    if task=='A4':return abs(x-args[1])
    if task=='A5':
        k=args[1]
        if not 0<=k<=31:raise ValueError('rotate domain')
        return ((u<<k)|(u>>(32-k)))&MASK
    if task=='A6':return ((x&4095)^2048)-2048
    if task=='L1':return u.bit_count()
    if task=='L2':return (u&-u).bit_length()-1 if u else 32
    if task=='L3':return len(str(abs(x)))
    if task=='L4':return gcd(*args)
    if task=='L5':
        if x<1:raise ValueError('positive input required')
        return (x-1).bit_length()
    return sum(int(d)*(1 if i%2==0 else -1) for i,d in enumerate(reversed(str(abs(x)))))
