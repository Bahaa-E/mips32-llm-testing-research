probe:
    beq  $a0, $zero, p_zero
    nop
    li   $t0, 0
    li   $t1, 1
p_loop:
    and  $t2, $a0, $t1
    bne  $t2, $zero, p_done
    nop
    addi $t0, $t0, 1
    sll  $t1, $t1, 1
    bne  $t1, $zero, p_loop
    nop
    li   $v0, 32
    jr   $ra
    nop
p_done:
    move $v0, $t0
    jr   $ra
    nop
p_zero:
    li   $v0, 32
    jr   $ra
    nop