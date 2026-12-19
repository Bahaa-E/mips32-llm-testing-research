probe:
    li  $v0, 32
    beq $a0, $zero, p_ret
    nop
    li  $t0, 1
    li  $t1, 0
p_loop:
    and $t2, $a0, $t0
    bne $t2, $zero, p_ret
    nop
    sll $t0, $t0, 1
    addi $t1, $t1, 1
    li  $t2, 32
    bne $t1, $t2, p_loop
    nop
p_ret:
    jr  $ra
    nop