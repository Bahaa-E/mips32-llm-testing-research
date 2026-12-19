probe:
    li  $v0, 0              # default: arrays are equal
    ble $a2, $zero, p_ret   # length 0 → equal
    addiu $sp, $sp, -24     # allocate 24 bytes (8-byte aligned)
    sw  $ra, 20($sp)        # save return address
    sw  $s0, 16($sp)        # save $s0
    sw  $s1, 12($sp)        # save $s1
    move $s0, $a0           # $s0 = base of array A
    move $s1, $a1           # $s1 = base of array B
    li  $t0, 0              # index = 0

p_loop:
    sll $t1, $t0, 2         # byte offset = index * 4
    add $t2, $s0, $t1       # address of A[index]
    add $t3, $s1, $t1       # address of B[index]
    lw  $t4, 0($t2)         # load A[index]
    lw  $t5, 0($t3)         # load B[index]
    blt $t4, $t5, p_less    # A[index] < B[index]
    nop
    bgt $t4, $t5, p_greater # A[index] > B[index]
    nop
    addiu $t0, $t0, 1       # index++
    blt $t0, $a2, p_loop    # continue if index < length
    nop

    # All elements equal
    li  $v0, 0
    j   p_ret
    nop

p_less:
    li  $v0, -1
    j   p_ret
    nop

p_greater:
    li  $v0, 1

p_ret:
    lw  $s1, 12($sp)        # restore $s1
    lw  $s0, 16($sp)        # restore $s0
    lw  $ra, 20($sp)        # restore return address
    addiu $sp, $sp, 24      # deallocate stack frame
    jr  $ra
    nop