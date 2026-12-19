probe:
    li      $v0, 0
    li      $t0, 32
    li      $t1, 1
p_loop:
    and     $t2, $a0, $t1
    beq     $t2, $zero, p_next
    nop
    addi    $v0, $v0, 1
p_next:
    sll     $t1, $t1, 1
    addi    $t0, $t0, -1
    bne     $t0, $zero, p_loop
    nop
    jr      $ra
    nop