probe:
    move $v0, $zero
    move $t0, $zero
p_loop:
    beq $a1, $zero, p_end
    nop
    lw $t1, 0($a0)
    addiu $a0, $a0, 4
    addu $t0, $t0, $t1
    addiu $a1, $a1, -1
    bgez $t0, p_compare
    nop
    move $t0, $zero
    j p_loop
    nop
p_compare:
    slt $t2, $v0, $t0
    beq $t2, $zero, p_loop
    nop
    move $v0, $t0
    j p_loop
    nop
p_end:
    jr $ra
    nop