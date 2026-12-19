probe:
    # Preserve registers
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    # Initialize
    move    $s0, $a0        # s0 = array base
    move    $s1, $a1        # s1 = length
    li      $s2, 0          # s2 = running sum
    li      $s3, 0          # s3 = loop index i (0 to length-1)

p_loop:
    beq     $s3, $s1, p_done
    nop

    # Load a[i]
    sll     $t0, $s3, 2     # i * 4
    addu    $t0, $t0, $s0   # base + offset
    lw      $s4, 0($t0)     # s4 = a[i]

    # Prepare arguments for lowmul
    move    $a0, $s4        # arg1: a[i]
    addi    $a1, $s3, 1     # arg2: i + 1
    jal     lowmul
    nop

    # Accumulate result
    addu    $s2, $s2, $v0

    # Increment index
    addi    $s3, $s3, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s2

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 32
    jr      $ra
    nop