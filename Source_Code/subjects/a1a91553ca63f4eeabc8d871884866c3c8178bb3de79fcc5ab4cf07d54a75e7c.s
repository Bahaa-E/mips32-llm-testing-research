probe:
    li  $v0, 0              # default: arrays are equal
    ble $a2, $zero, p_ret   # length 0 → equal
    addiu $sp, $sp, -24     # allocate 24 bytes (8-byte aligned)
    sw  $ra, 20($sp)        # save return address
    sw  $s0, 16($sp)        # save $s0
    sw  $s1, 12($sp)        # save $s1
    move $s0, $a0           # $s0 = base pointer of array A
    move $s1, $a1           # $s1 = base pointer of array B
    li  $t0, 0              # $t0 = index i

p_loop:
    bge $t0, $a2, p_eq      # i >= length → all elements equal
    sll $t1, $t0, 2         # $t1 = i * 4 (word offset)
    add $t2, $s0, $t1       # $t2 = address of A[i]
    add $t3, $s1, $t1       # $t3 = address of B[i]
    lw  $t4, 0($t2)         # $t4 = A[i]
    lw  $t5, 0($t3)         # $t5 = B[i]
    beq $t4, $t5, p_next    # elements equal → advance index
    bgt $t4, $t5, p_gt      # A[i] > B[i] → return 1
    li  $v0, -1             # A[i] < B[i] → return -1
    j   p_ret
    nop

p_gt:
    li  $v0, 1              # A[i] > B[i] → return 1
    j   p_ret
    nop

p_next:
    addiu $t0, $t0, 1       # i++
    j   p_loop
    nop

p_eq:
    li  $v0, 0              # all elements equal → return 0

p_ret:
    lw  $s1, 12($sp)        # restore $s1
    lw  $s0, 16($sp)        # restore $s0
    lw  $ra, 20($sp)        # restore return address
    addiu $sp, $sp, 24      # deallocate stack frame
    jr  $ra
    nop