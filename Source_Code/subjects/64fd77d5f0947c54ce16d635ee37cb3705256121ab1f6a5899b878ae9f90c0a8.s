probe:
    move $t0, $zero
    move $v0, $zero
    beq $a1, $zero, p_done
    nop
p_loop:
    lw $t1, 0($a0)
    addiu $a0, $a0, 4
    addu $t0, $t0, $t1
    bgez $t0, p_compare
    nop
    move $t0, $zero
p_compare:
    slt $t2, $v0, $t0
    beq $t2, $zero, p_next
    nop
    move $v0, $t0
p_next:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_loop
    nop
p_done:
    jr $ra
    nop