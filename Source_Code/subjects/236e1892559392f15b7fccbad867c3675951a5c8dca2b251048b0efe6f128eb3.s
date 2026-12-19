probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_probe_body
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_probe_body:
    # Save caller-saved registers we will use
    addiu   $sp, $sp, -28
    sw      $t0,  0($sp)
    sw      $t1,  4($sp)
    sw      $t2,  8($sp)
    sw      $t3, 12($sp)
    sw      $t4, 16($sp)
    sw      $t5, 20($sp)
    sw      $t6, 24($sp)

    # Special case: length 0 -> return 0
    beq     $a1, $zero, p_pb_zero
    nop

    # Special case: length 1 -> return 1
    li      $t0, 1
    beq     $a1, $t0, p_pb_one
    nop

    # Initialize: best = 1, cur = 1
    li      $t0, 1          # best
    li      $t1, 1          # cur
    li      $t2, 1          # i (index)

p_pb_loop:
    # Load a[i-1] and a[i]
    sll     $t3, $t2, 2
    add     $t4, $a0, $t3
    lw      $t5, -4($t4)    # a[i-1]
    lw      $t6,   0($t4)   # a[i]

    # if a[i] > a[i-1]  (signed)
    slt     $t3, $t5, $t6
    beq     $t3, $zero, p_pb_reset
    nop

    # cur += 1
    addiu   $t1, $t1, 1

    # if cur > best: best = cur
    slt     $t3, $t0, $t1
    beq     $t3, $zero, p_pb_next
    nop
    move    $t0, $t1

    j       p_pb_next
    nop

p_pb_reset:
    li      $t1, 1          # cur = 1

p_pb_next:
    addiu   $t2, $t2, 1
    blt     $t2, $a1, p_pb_loop
    nop

    # Return best
    move    $v0, $t0
    j       p_pb_ret
    nop

p_pb_zero:
    li      $v0, 0
    j       p_pb_ret
    nop

p_pb_one:
    li      $v0, 1

p_pb_ret:
    lw      $t0,  0($sp)
    lw      $t1,  4($sp)
    lw      $t2,  8($sp)
    lw      $t3, 12($sp)
    lw      $t4, 16($sp)
    lw      $t5, 20($sp)
    lw      $t6, 24($sp)
    addiu   $sp, $sp, 28
    jr      $ra
    nop