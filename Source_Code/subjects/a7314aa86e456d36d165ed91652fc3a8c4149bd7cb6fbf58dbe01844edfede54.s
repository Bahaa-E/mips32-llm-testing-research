probe:
    # Preserve registers
    subu    $sp, $sp, 32
    sw      $ra, 28($sp)
    sw      $s0, 24($sp)
    sw      $s1, 20($sp)
    sw      $s2, 16($sp)
    sw      $s3, 12($sp)

    # Initialize
    move    $s0, $a0        # Base address
    move    $s1, $a1        # Length
    li      $s2, 0          # Running sum
    li      $s3, 0          # Index counter

p_loop:
    beq     $s3, $s1, p_done
    nop

    # Load element
    sll     $t0, $s3, 2
    addu    $t0, $t0, $s0
    lw      $t1, 0($t0)

    # Check if positive (item > 0)
    blez    $t1, p_next
    nop

    # Prepare call to positive(item)
    move    $a0, $t1
    jal     positive
    nop

    # Add result to sum (modulo 2^32 is implicit in add)
    addu    $s2, $s2, $v0

p_next:
    addi    $s3, $s3, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s2

    # Restore registers
    lw      $s3, 12($sp)
    lw      $s2, 16($sp)
    lw      $s1, 20($sp)
    lw      $s0, 24($sp)
    lw      $ra, 28($sp)
    addu    $sp, $sp, 32
    jr      $ra
    nop