probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    li      $v0, 0
    li      $t0, 0
p_loop:
    slt     $t1, $t0, $a1
    beq     $t1, $zero, p_done
    nop
    sll     $t1, $t0, 2
    add     $t1, $a0, $t1
    lw      $t2, 0($t1)
    add     $v0, $v0, $t2
    addi    $t0, $t0, 1
    j       p_loop
    nop
p_done:
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop