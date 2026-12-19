probe:
    addu $v0,$a0,$a1
    xor $t0,$a0,$a1
    bltz $t0,p_done
    nop
    xor $t1,$a0,$v0
    bgez $t1,p_done
    nop
    lui $t2,0x8000
    srl $t3,$v0,31
    subu $v0,$t2,$t3
p_done:
    jr $ra
    nop