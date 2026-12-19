probe:
    addu $v0, $zero, $zero
    addu $t0, $zero, $zero
    beq $a1, $zero, p_done
    nop
p_loop:
    lw $t1, 0($a0)
    addiu $a0, $a0, 4
    addu $t0, $t0, $t1
    bgez $t0, p_compare
    nop
    addu $t0, $zero, $zero
p_compare:
    slt $t2, $v0, $t0
    beq $t2, $zero, p_next
    nop
    addu $v0, $t0, $zero
p_next:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_loop
    nop
p_done:
    jr $ra
    nop