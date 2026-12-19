probe:
    li  $v0, 0              # default: arrays are equal
    ble $a2, $zero, p_ret   # length 0 → equal
    addi $sp, $sp, -8       # align stack to 8-byte boundary
    sw   $ra, 4($sp)        # save return address
    sw   $fp, 0($sp)        # save frame pointer
    move $fp, $sp           # establish frame pointer

    li   $t0, 0             # loop counter i = 0

p_loop:
    bge  $t0, $a2, p_eq     # i >= length → all elements equal

    # Load current elements from both arrays
    sll  $t1, $t0, 2        # byte offset = i * 4
    add  $t2, $a0, $t1      # address of A[i]
    add  $t3, $a1, $t1      # address of B[i]
    lw   $t4, 0($t2)        # t4 = A[i]
    lw   $t5, 0($t3)        # t5 = B[i]

    # Signed comparison of A[i] vs B[i]
    beq  $t4, $t5, p_next   # elements equal → continue
    blt  $t4, $t5, p_neg    # A[i] < B[i] → return -1
    li   $v0, 1             # A[i] > B[i] → return +1
    j    p_ret
    nop

p_neg:
    li   $v0, -1            # return -1
    j    p_ret
    nop

p_next:
    addi $t0, $t0, 1        # i++
    j    p_loop
    nop

p_eq:
    li   $v0, 0             # all elements equal → return 0

p_ret:
    lw   $fp, 0($sp)        # restore frame pointer
    lw   $ra, 4($sp)        # restore return address
    addi $sp, $sp, 8        # restore stack pointer
    jr   $ra                # return to caller
    nop