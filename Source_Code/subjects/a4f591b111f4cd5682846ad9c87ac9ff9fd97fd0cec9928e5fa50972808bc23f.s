probe:
    li  $v0, 0              # default: equal
    li  $t0, 0              # index i = 0
p_loop:
    bge $t0, $a2, p_done    # i >= n -> done
    nop
    sll $t1, $t0, 2         # byte offset = i * 4
    add $t2, $a0, $t1       # address of A[i]
    add $t3, $a1, $t1       # address of B[i]
    lw  $t4, 0($t2)         # load A[i]
    lw  $t5, 0($t3)         # load B[i]
    bgt $t4, $t5, p_ret_m1  # A[i] > B[i]
    nop
    blt $t4, $t5, p_ret_p1  # A[i] < B[i]
    nop
    addi $t0, $t0, 1        # i++
    j    p_loop             # next element
    nop
p_ret_m1:
    li  $v0, -1
    j    p_ret
    nop
p_ret_p1:
    li  $v0, 1
    j    p_ret
    nop
p_done:
    li  $v0, 0              # all elements equal
p_ret:
    jr  $ra                 # return to caller
    nop