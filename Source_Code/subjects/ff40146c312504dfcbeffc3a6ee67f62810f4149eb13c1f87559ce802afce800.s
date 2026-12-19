probe:
    li      $v0, 0              # default result = 0
    slti    $t0, $a1, 2         # need at least 2 elements
    beq     $t0, $zero, p_ret
    nop
    move    $t1, $a0            # current pointer
    lw      $t2, 0($t1)         # min so far
    addi    $t3, $t1, 4         # pointer for j
p_loop:
    lw      $t4, 0($t3)         # a[j]
    sub     $t5, $t4, $t2       # a[j] - min
    bgtle   $t5, $zero, p_upd   # if diff <= 0 skip
    nop
    move    $v0, $t5            # new best
p_upd:
    blt     $t4, $t2, p_min     # if a[j] < min
    nop
    addi    $t3, $t3, 4         # advance j
    bne     $t3, $a0, p_loop_end
    nop
    j       p_ret
    nop
p_loop_end:
    bne     $t3, $a1, p_loop
    nop
p_min:
    move    $t2, $t4            # update min
    addi    $t3, $t3, 4
    bne     $t3, $a0, p_loop_end
    nop
    j       p_ret
    nop
p_ret:
    jr      $ra
    nop