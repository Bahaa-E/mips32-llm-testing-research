probe:
    move $v0, $zero
    beq $a1, $zero, p_end
    nop
p_sum:
    lw $t0, 0($a0)
    addiu $a0, $a0, 4
    addu $v0, $v0, $t0
    addiu $a1, $a1, -1
    bne $a1, $zero, p_sum
    nop
p_end:
    jr $ra
    nop