probe:
    li  $v0, 1
    li  $t0, 2
    li  $t1, 31
p_loop:
    slti $t2, $a0, $t0
    bne $t2, $zero, p_done
    nop
    addi $t1, $t1, -1
    sll  $t0, $t0, 1
    bne $t1, $zero, p_loop
    nop
p_done:
    move $v0, $t0
    jr   $ra
    nop