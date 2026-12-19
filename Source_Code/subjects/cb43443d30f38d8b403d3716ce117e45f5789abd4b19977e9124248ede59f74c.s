probe:
    li      $v0, 1
    li      $t0, 0
p_loop:
    slt     $t1, $t0, $a1
    beq     $t1, $zero, p_done
    nop
    sll     $t1, $t0, 2
    add     $t1, $a0, $t1
    lw      $t2, 0($t1)
    addi    $t3, $t0, 1
    slt     $t4, $t3, $a1
    beq     $t4, $zero, p_done
    nop
    sll     $t4, $t3, 2
    add     $t4, $a0, $t4
    lw      $t5, 0($t4)
    slt     $t6, $t5, $t2
    beq     $t6, $zero, p_next
    nop
    li      $v0, 0
    j       p_done
    nop
p_next:
    move    $t0, $t3
    j       p_loop
    nop
p_done:
    jr      $ra
    nop