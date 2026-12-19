probe:
    li   $v0, 1
    li   $t0, 2
p_loop:
    slt  $t1, $t0, $a0
    beq  $t1, $zero, p_done
    nop
    sll  $t0, $t0, 1
    addi $v0, $v0, 1
    j    p_loop
    nop
p_done:
    jr   $ra
    nop