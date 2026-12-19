probe:
    sra $t0,$a0,31
    xor $v0,$a0,$t0
    subu $v0,$v0,$t0
    sra $t1,$a1,31
    xor $a1,$a1,$t1
    subu $a1,$a1,$t1
p_gcd:
    beq $a1,$zero,p_done
    nop
    divu $v0,$a1
    move $v0,$a1
    mfhi $a1
    j p_gcd
    nop
p_done:
    jr $ra
    nop