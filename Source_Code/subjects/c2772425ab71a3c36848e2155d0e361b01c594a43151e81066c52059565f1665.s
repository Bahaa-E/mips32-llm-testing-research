probe:
    li  $v0, 0
    li  $t0, 0
    beq $a2, $t0, p_done
    nop
p_loop:
    sll $t1, $t0, 2
    add $t2, $a0, $t1
    lw  $t3, 0($t2)
    add $t4, $a1, $t1
    lw  $t5, 0($t4)
    bne $t3, $t5, p_skip
    nop
    addi $v0, $v0, 1
p_skip:
    addi $t0, $t0, 1
    blt  $t0, $a2, p_loop
    nop
p_done:
    jr  $ra
    nop