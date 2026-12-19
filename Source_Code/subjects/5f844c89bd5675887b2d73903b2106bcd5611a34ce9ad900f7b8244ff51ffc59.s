probe:
    li   $v0, 0
    slti $t0, $a1, 2
    bne  $t0, $zero, p_done
    nop
    move $t0, $zero
p_loop:
    sll  $t1, $t0, 2
    add  $t2, $a0, $t1
    lw   $t3, 0($t2)
    lw   $t4, 4($t2)
    sra  $t5, $t3, 31
    sra  $t6, $t4, 31
    sltu $t7, $zero, $t3
    sltu $t8, $zero, $t4
    sltiu $t9, $t5, 1
    and  $t9, $t7, $t9
    sltiu $t1, $t6, 1
    and  $t1, $t8, $t1
    and  $t1, $t5, $t1
    and  $t2, $t9, $t6
    add  $t1, $t1, $t2
    add  $v0, $v0, $t1
    addi $t0, $t0, 1
    addi $t5, $t0, 1
    slt  $t5, $t5, $a1
    bne  $t5, $zero, p_loop
    nop
p_done:
    jr   $ra
    nop