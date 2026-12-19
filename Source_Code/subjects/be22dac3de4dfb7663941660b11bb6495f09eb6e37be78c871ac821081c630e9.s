probe:
    li  $v0, 0              # default: equal
    li  $t0, 0              # index i = 0
p_loop:
    bge $t0, $a2, p_done    # i >= n -> done
    nop
    sll $t1, $t0, 2         # byte offset = i * 4
    add $t2, $a0, $t1       # &A[i]
    add $t3, $a1, $t1       # &B[i]
    lw  $t4, 0($t2)         # A[i]
    lw  $t5, 0($t3)         # B[i]
    blt $t4, $t5, p_less    # A[i] < B[i]
    nop
    bgt $t4, $t5, p_greater # A[i] > B[i]
    nop
    addi $t0, $t0, 1        # i++
    j    p_loop
    nop
p_less:
    li  $v0, -1             # return -1
    j    p_done
    nop
p_greater:
    li  $v0, 1              # return +1
    nop
p_done:
    jr  $ra
    nop