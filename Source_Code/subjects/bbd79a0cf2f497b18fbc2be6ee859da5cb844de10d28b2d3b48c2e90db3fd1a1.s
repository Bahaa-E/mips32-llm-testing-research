probe:
    addu $v0, $zero, $zero
    beq $a1, $zero, p_exit
    nop
p_sum:
    lw $t0, 0($a0)
    addiu $a0, $a0, 4
    addu $v0, $v0, $t0
    addiu $a1, $a1, -1
    bne $a1, $zero, p_sum
    nop
p_exit:
    jr $ra
    nop