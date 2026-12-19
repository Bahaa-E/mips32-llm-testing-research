probe:
    li  $v0, 0              # default: arrays are equal
    beq $a2, $zero, p_ret   # length 0 → equal
    nop
    li  $t0, 0              # loop counter i = 0

p_loop:
    sll $t1, $t0, 2         # byte offset = i * 4
    add $t2, $a0, $t1       # address of A[i]
    add $t3, $a1, $t1       # address of B[i]
    lw  $t4, 0($t2)         # load A[i]
    lw  $t5, 4($t3)         # load B[i]
    slt $t6, $t4, $t5       # A[i] < B[i] ?
    bne $t6, $zero, p_less  # yes → return −1
    nop
    slt $t6, $t5, $t4       # B[i] < A[i] ?
    bne $t6, $zero, p_greater # yes → return +1
    nop
    addi $t0, $t0, 1        # i++
    blt  $t0, $a2, p_loop   # continue if i < length
    nop

p_ret:
    jr  $ra
    nop

p_less:
    li  $v0, -1             # −1 in two's complement
    jr  $ra
    nop

p_greater:
    li  $v0, 1              # +1
    jr  $ra
    nop