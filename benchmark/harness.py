"""Emit standalone SPIM/MARS reference programs. Stdin first gives case count.
A row prints signed return value and a bitmask (1 ABI post-return, 2 read-only data
for indices 0..n-1, 4 helper call count == n). Note:
  - refsource() expects an external compiler.s (not bundled; extracted A1.s..V6.s are included).
  - $sp 8-byte alignment is checked post-return ($sp == 0x7fffeee0), not at helper call sites.
  - Helper stubs check call count only (not argument values passed to magnitude/positive/lowmul).
  - Data buffers h_a/h_b lack guard canaries around indices outside 0..n-1.
Trusted references may run in batches. Generated subjects require one case per process.
"""
import re,json,subprocess,hashlib,time,sys,concurrent.futures
from pathlib import Path
from fixtures import tasks,single,pairs,triple,p
def refsource(t):
 text=(p/'compiler.s').read_text()
 s=text.split('\n'+t+':',1)[1].split('\n\t.end\t'+t,1)[0]
 s='\n'.join(l.split('#')[0].rstrip() for l in s.splitlines() if not l.strip().startswith('.'))
 assert not re.search(r'(\$25\b|\$t9)',s)
 s=re.sub(r'\$1\b','$t9',s).replace('$BB','ref_bb').replace('divu\t$zero, ','divu\t')
 s=re.sub(r'(teq\s+\$\w+,\s*\$zero),\s*7',r'\1',s)
 return 'probe:\n'+'\n'.join(l for l in s.splitlines() if l.strip())+'\n'
def flat(t,q):
 return q if t in single or t in pairs or t in triple else [len(q[0]),*[x for a in q for x in a]]
def source(t,body):
 h=[];emit=h.append
 def read(r):emit('li $v0,5\nsyscall\nmove '+r+',$v0')
 read('$t0');emit('sw $t0,h_remaining\nh_next:\nlw $t0,h_remaining\nbeqz $t0,h_exit\naddiu $t0,$t0,-1\nsw $t0,h_remaining\nsw $zero,h_calls\nli $sp,0x7fffeee0\nsw $gp,h_gp')
 regs=[f'$s{i}' for i in range(8)]+['$fp']
 for i,r in enumerate(regs):emit(f'li {r},{251+i*73}')
 bufs=[] if t in pairs or t in single or t in triple else ['h_a','h_b'] if t in ('R5','P5') else ['h_a']
 if bufs:
  read('$t0');emit('sw $t0,h_n')
  for b in bufs:
   emit(f'lw $t0,h_n\nla $t1,{b}\nla $t2,{b}_orig\n{b}_load:\nbeqz $t0,{b}_end')
   read('$t3');emit(f'sw $t3,0($t1)\nsw $t3,0($t2)\naddiu $t1,$t1,4\naddiu $t2,$t2,4\naddiu $t0,$t0,-1\nb {b}_load\n{b}_end:')
  emit('la $a0,h_a');emit('la $a1,h_b\nlw $a2,h_n' if len(bufs)==2 else 'lw $a1,h_n')
 else:
  for i in range(3 if t in triple else 2 if t in pairs else 1):read(f'$a{i}')
 emit('jal probe\nsw $v0,h_ret\nmove $t7,$zero')
 checks=[('li $t6,0x7fffeee0','$sp'),('lw $t6,h_gp','$gp')]+[(f'li $t6,{251+i*73}',r) for i,r in enumerate(regs)]
 for i,(load,r) in enumerate(checks):emit(f'{load}\nbeq {r},$t6,h_ok{i}\nori $t7,$t7,1\nh_ok{i}:')
 for b in bufs:
  emit(f'lw $t0,h_n\nla $t1,{b}\nla $t2,{b}_orig\n{b}_chk:\nbeqz $t0,{b}_done\nlw $t3,0($t1)\nlw $t4,0($t2)\nbeq $t3,$t4,{b}_equal\nori $t7,$t7,2\n{b}_equal:\naddiu $t1,$t1,4\naddiu $t2,$t2,4\naddiu $t0,$t0,-1\nb {b}_chk\n{b}_done:')
 helper={'P3':'magnitude','P4':'positive','P6':'lowmul'}.get(t)
 if helper:emit('lw $t0,h_calls\nlw $t1,h_n\nbeq $t0,$t1,h_hok\nori $t7,$t7,4\nh_hok:')
 emit('lw $a0,h_ret\nli $v0,1\nsyscall\nli $a0,32\nli $v0,11\nsyscall\nmove $a0,$t7\nli $v0,1\nsyscall\nli $a0,10\nli $v0,11\nsyscall\nb h_next\nh_exit:\nli $v0,10\nsyscall')
 if helper:
  emit(helper+':')
  emit({'magnitude':'sra $t0,$a0,31\nxor $v0,$a0,$t0\nsubu $v0,$v0,$t0','positive':'move $v0,$zero\nblez $a0,h_pos\nmove $v0,$a0\nh_pos:','lowmul':'multu $a0,$a1\nmflo $v0'}[helper])
  emit('lw $t0,h_calls\naddiu $t0,$t0,1\nsw $t0,h_calls')
  for i,r in enumerate(['$v1']+[f'$a{i}' for i in range(4)]+[f'$t{i}' for i in range(10)]):emit(f'li {r},{641+i}')
  emit('jr $ra')
 lines='\n'.join(h).splitlines()
 src='\n'.join(l+('\nnop' if l.split()[0] in ('beqz','blez','b','beq','jal','jr') else '') for l in lines)
 return '.data\n.align 2\n'+''.join(f'h_{n}: .word 0\n' for n in ('n','remaining','calls','gp','ret'))+''.join(f'{b}: .space 64\n{b}_orig: .space 64\n' for b in bufs)+'.text\n.globl main\nmain:\n'+src+'\n'+body
def create():
 d=p/'asm';d.mkdir(exist_ok=True)
 for t in tasks:
  s=refsource(t);(d/f'{t}.s').write_text(s);(d/f'{t}_driver.s').write_text(source(t,s))
if __name__=='__main__':create()
