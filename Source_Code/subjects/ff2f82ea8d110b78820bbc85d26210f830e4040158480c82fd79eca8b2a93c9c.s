probe:
    li      $v0, 0              # result = 0
    li      $t0, 0              # index i = 0
    beq     $a2, $t0, p_done    # if length == 0, done
    nop
    move    $t1, $a0            # ptr to array A
    move    $t2, $a1            # ptr to array B
p_loop:
    lw      $t3, 0($t1)         # load A[i]
    lw      $t4, 0($t2)         # load B[i]
    bne     $t3, $t4, p_next    # if different, skip
    nop
    addi    $v0, $v0, 1         # result++
p_next:
    addi    $t0, $t0, 1         # i++
    addi    $t1, $t1, 4         # advance A ptr
    addi    $t2, $t2, 4         # advance B ptr
    bne     $t0, $a2, p_loop    # loop if i != length
    nop
p_done:
    jr      $ra
    nop