probe:
    li      $v0, 0              # result = 0
    li      $t0, 0              # index i = 0
    beq     $a2, $t0, p_done    # if length == 0, skip loop
    nop
p_loop:
    sll     $t1, $t0, 2         # byte offset = i * 4
    add     $t2, $a0, $t1       # address of A[i]
    add     $t3, $a1, $t1       # address of B[i]
    lw      $t4, 0($t2)         # load A[i]
    lw      $t5, 0($t3)         # load B[i]
    bne     $t4, $t5, p_next    # if A[i] != B[i], skip
    nop
    addi    $v0, $v0, 1         # result++
p_next:
    addi    $t0, $t0, 1         # i++
    blt     $t0, $a2, p_loop    # if i < length, continue
    nop
p_done:
    jr      $ra                 # return
    nop