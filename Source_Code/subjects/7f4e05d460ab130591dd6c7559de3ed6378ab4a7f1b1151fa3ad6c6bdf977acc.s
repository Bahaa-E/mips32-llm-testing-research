probe:
    addu $v0,$a0,$a1
    xor $t0,$a0,$a1
    bltz $t0,p_done
    nop
    xor $t1,$a0,$v0
    bgez $t1,p_done
    nop
    sra $t2,$a0,31
    li $v0,0x7fffffff
    xor $v0,$v0,$t2
p_done:
    jr $ra
    nop