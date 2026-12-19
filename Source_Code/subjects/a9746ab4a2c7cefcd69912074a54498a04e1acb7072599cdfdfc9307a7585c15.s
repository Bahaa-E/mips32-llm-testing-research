probe:
    addu $v0, $zero, $zero
    beq $a2, $zero, p_done
    nop
p_pair:
    lw $t0, 0($a0)
    lw $t1, 0($a1)
    addiu $a0, $a0, 4
    xor $t2, $t0, $t1
    sltiu $t2, $t2, 1
    addu $v0, $v0, $t2
    addiu $a1, $a1, 4
    addiu $a2, $a2, -1
    bne $a2, $zero, p_pair
    nop
p_done:
    jr $ra
    nop