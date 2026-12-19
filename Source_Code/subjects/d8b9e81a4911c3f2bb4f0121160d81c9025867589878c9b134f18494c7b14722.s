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
    li      $s3, 0          # Loop index

p_loop:
    bge     $s3, $s1, p_done
    nop

    # Load element
    sll     $t0, $s3, 2
    addu    $t0, $t0, $s0
    lw      $a0, 0($t0)

    # Check if positive
    blez    $a0, p_next
    nop

    # Call supplied function 'positive'
    # Note: The prompt implies 'positive' is a label/function provided externally
    jal     positive
    nop

    # Add result to sum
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