probe:
    move $v0, $zero
    addiu $a1, $a1, -1
    blez $a1, p_done
    nop
    lw $t0, 0($a0)
p_pair:
    lw $t1, 4($a0)
    addiu $a0, $a0, 4
    slt $t2, $t0, $t1
    addu $v0, $v0, $t2
    move $t0, $t1
    addiu $a1, $a1, -1
    bne $a1, $zero, p_pair
    nop
p_done:
    jr $ra
    nop