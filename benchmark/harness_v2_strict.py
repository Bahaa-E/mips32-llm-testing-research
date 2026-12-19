"""Strict MIPS32 harness template (v2) addressing all three blind spots in harness.py.
NOTE: Historical archived runs (slots.csv / mars.tsv / QtSpim_Results.zip) used harness.py.
Use this template for new reruns (e.g., E8/R256 in QtSpim or 3-round repair experiments).

Added checks (mask bits):
  bit 1 (ABI):        $sp post-return, $gp, $s0-$s7, $fp, AND 8-byte $sp alignment inside helpers!
  bit 2 (RO_MEM):     read-only arrays 0..n-1 AND 0xDEADBEEF guard canaries before/after h_a/h_b!
  bit 4 (HELPER_CNT): helper call count == n AND exact argument check ($a0 == h_a[i], $a1 == i+1)!
"""
from pathlib import Path
from fixtures import single, pairs, triple

CANARY = 0xDEADBEEF

def source_strict(t, body):
    h = []; emit = h.append
    def read(r): emit('li $v0,5\nsyscall\nmove ' + r + ',$v0')
    read('$t0')
    emit('sw $t0,h_remaining\nh_next:\nlw $t0,h_remaining\nbeqz $t0,h_exit\naddiu $t0,$t0,-1\nsw $t0,h_remaining')
    emit('sw $zero,h_calls\nsw $zero,h_sp_align_bad\nsw $zero,h_arg_bad\nli $sp,0x7fffeee0\nsw $gp,h_gp')
    regs = [f'$s{i}' for i in range(8)] + ['$fp']
    for i, r in enumerate(regs): emit(f'li {r},{251+i*73}')
    bufs = [] if t in pairs or t in single or t in triple else ['h_a', 'h_b'] if t in ('R5', 'P5') else ['h_a']
    if bufs:
        read('$t0'); emit('sw $t0,h_n')
        for b in bufs:
            # Plant 0xDEADBEEF guard canaries before and after buffer (all 16 slots initialized)
            emit(f'li $t5,{CANARY:#x}\nsw $t5,{b}_pre\nla $t1,{b}\nli $t4,16\n{b}_clr:\nsw $t5,0($t1)\naddiu $t1,$t1,4\naddiu $t4,$t4,-1\nbnez $t4,{b}_clr\nsw $t5,{b}_post')
            emit(f'lw $t0,h_n\nla $t1,{b}\nla $t2,{b}_orig\n{b}_load:\nbeqz $t0,{b}_end')
            read('$t3'); emit(f'sw $t3,0($t1)\nsw $t3,0($t2)\naddiu $t1,$t1,4\naddiu $t2,$t2,4\naddiu $t0,$t0,-1\nb {b}_load\n{b}_end:')
        emit('la $a0,h_a'); emit('la $a1,h_b\nlw $a2,h_n' if len(bufs) == 2 else 'lw $a1,h_n')
    else:
        for i in range(3 if t in triple else 2 if t in pairs else 1): read(f'$a{i}')
    emit('jal probe\nsw $v0,h_ret\nmove $t7,$zero')
    # Check post-return ABI registers + helper-site 8-byte alignment flag
    checks = [('li $t6,0x7fffeee0', '$sp'), ('lw $t6,h_gp', '$gp')] + [(f'li $t6,{251+i*73}', r) for i, r in enumerate(regs)]
    for i, (load, r) in enumerate(checks):
        emit(f'{load}\nbeq {r},$t6,h_ok{i}\nori $t7,$t7,1\nh_ok{i}:')
    emit('lw $t6,h_sp_align_bad\nbeqz $t6,h_spok\nori $t7,$t7,1\nh_spok:')
    # Check read-only arrays AND guard canaries (pre, post, and unused slots n..15)
    for b in bufs:
        emit(f'li $t5,{CANARY:#x}\nlw $t3,{b}_pre\nbeq $t3,$t5,h_{b}pre_ok\nori $t7,$t7,2\nh_{b}pre_ok:')
        emit(f'lw $t3,{b}_post\nbeq $t3,$t5,h_{b}post_ok\nori $t7,$t7,2\nh_{b}post_ok:')
        emit(f'lw $t0,h_n\nla $t1,{b}\nla $t2,{b}_orig\n{b}_chk:\nbeqz $t0,{b}_done\nlw $t3,0($t1)\nlw $t4,0($t2)\nbeq $t3,$t4,{b}_equal\nori $t7,$t7,2\n{b}_equal:\naddiu $t1,$t1,4\naddiu $t2,$t2,4\naddiu $t0,$t0,-1\nb {b}_chk\n{b}_done:')
        emit(f'lw $t0,h_n\nli $t4,16\nsub $t4,$t4,$t0\n{b}_can:\nbeqz $t4,{b}_cdone\nlw $t3,0($t1)\nbeq $t3,$t5,{b}_cok\nori $t7,$t7,2\n{b}_cok:\naddiu $t1,$t1,4\naddiu $t4,$t4,-1\nb {b}_can\n{b}_cdone:')
    helper = {'P3': 'magnitude', 'P4': 'positive', 'P6': 'lowmul'}.get(t)
    if helper:
        emit('lw $t0,h_calls\nlw $t1,h_n\nbeq $t0,$t1,h_hok\nori $t7,$t7,4\nh_hok:')
        emit('lw $t0,h_arg_bad\nbeqz $t0,h_aok\nori $t7,$t7,4\nh_aok:')
    emit('lw $a0,h_ret\nli $v0,1\nsyscall\nli $a0,32\nli $v0,11\nsyscall\nmove $a0,$t7\nli $v0,1\nsyscall\nli $a0,10\nli $v0,11\nsyscall\nb h_next\nh_exit:\nli $v0,10\nsyscall')
    if helper:
        emit(helper + ':')
        # Check 8-byte stack alignment AT helper entry!
        emit('andi $t0,$sp,7\nbeqz $t0,h_al_ok\nli $t0,1\nsw $t0,h_sp_align_bad\nh_al_ok:')
        # Check exact argument values: $a0 == h_a[h_calls] (and $a1 == h_calls + 1 for P6)
        emit('lw $t0,h_calls\nlw $t1,h_n\nslt $t2,$t0,$t1\nbeqz $t2,h_bad_arg')
        emit('sll $t2,$t0,2\nla $t3,h_a_orig\naddu $t3,$t3,$t2\nlw $t3,0($t3)\nbeq $a0,$t3,h_a0_ok\nh_bad_arg:\nli $t2,1\nsw $t2,h_arg_bad\nh_a0_ok:')
        if t == 'P6':
            emit('addiu $t2,$t0,1\nbeq $a1,$t2,h_a1_ok\nli $t2,1\nsw $t2,h_arg_bad\nh_a1_ok:')
        emit({'magnitude': 'sra $t0,$a0,31\nxor $v0,$a0,$t0\nsubu $v0,$v0,$t0',
              'positive': 'move $v0,$zero\nblez $a0,h_pos\nmove $v0,$a0\nh_pos:',
              'lowmul': 'multu $a0,$a1\nmflo $v0'}[helper])
        emit('lw $t0,h_calls\naddiu $t0,$t0,1\nsw $t0,h_calls')
        for i, r in enumerate(['$v1'] + [f'$a{i}' for i in range(4)] + [f'$t{i}' for i in range(10)]):
            emit(f'li {r},{641+i}')
        emit('jr $ra')
    lines = '\n'.join(h).splitlines()
    src = '\n'.join(l + ('\nnop' if l.split()[0] in ('beqz','blez','b','bnez','beq','jal','jr') else '') for l in lines)
    data = ''.join(f'h_{n}: .word 0\n' for n in ('n','remaining','calls','gp','ret','sp_align_bad','arg_bad'))
    data += ''.join(f'{b}_pre: .word 0\n{b}: .space 64\n{b}_post: .word 0\n{b}_orig: .space 64\n' for b in bufs)
    return '.data\n.align 2\n' + data + '.text\n.globl main\nmain:\n' + src + '\n' + body
