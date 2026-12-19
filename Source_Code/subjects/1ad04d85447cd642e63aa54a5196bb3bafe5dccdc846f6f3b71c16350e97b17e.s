probe:
    li   $v0, 0
    li   $t0, 0
    slti $t1, $a1, 2
    bne  $t1, $zero, p_ret
    nop
    addi $t1, $a1, -1
p_loop:
    sll  $t2, $t0, 2
    add  $t3, $a0, $t2
    lw   $t4, 0($t3)
    lw   $t5, 4($t3)
    slt  $t6, $zero, $t4
    slt  $t7, $t4, $zero
    slt  $t8, $zero, $t5
    slt  $t9, $t5, $zero
    and  $t6, $t6, $t9
    and  $t7, $t7, $t8
    or   $t6, $t6, $t7
    add  $v0, $v0, $t6
    addi $t0, $t0, 1
    slt  $t2, $t0, $t1
    bne  $t2, $zero, p_loop
    nop
p_ret:
    jr   $ra
    nop