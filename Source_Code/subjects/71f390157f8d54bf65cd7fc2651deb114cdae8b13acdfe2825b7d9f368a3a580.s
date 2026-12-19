probe:
    li  $t0, 1
    li  $t1, 1
p_loop:
    sll $t1, $t1, 1
    slt $t2, $t1, $a0
    bne $t2, $zero, p_loop
    nop
    move $v0, $t1
    jr  $ra
    nop