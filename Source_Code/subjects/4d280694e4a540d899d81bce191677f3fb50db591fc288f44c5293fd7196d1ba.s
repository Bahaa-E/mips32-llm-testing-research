probe:
    li      $v0, 0              # default result = 0
    slti    $t0, $a1, 2         # need at least 2 elements
    beq     $t0, $zero, p_ret
    nop
    move    $t1, $a0            # current pointer
    lw      $t2, 0($t1)         # min_so_far = a[0]
    li      $t3, 1              # j = 1
    addi    $t4, $t1, 4         # end pointer
p_loop:
    lw      $t5, 0($t4)         # a[j]
    sub     $t6, $t5, $t2       # a[j] - min_so_far
    bgt     $t6, $v0, p_update
    nop
p_skip:
    blt     $t5, $t2, p_newmin
    nop
p_next:
    addi    $t4, $t4, 4         # advance pointer
    addi    $t3, $t3, 1         # j++
    bne     $t3, $a1, p_loop
    nop
p_ret:
    jr      $ra
    nop
p_update:
    move    $v0, $t6            # result = a[j] - min_so_far
    j       p_skip
    nop
p_newmin:
    move    $t2, $t5            # min_so_far = a[j]
    j       p_next
    nop