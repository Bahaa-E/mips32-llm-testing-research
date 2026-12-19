probe:
    # Preserve $s0-$s7 on the stack
    subu    $sp, $sp, 36        # Allocate 36 bytes (8-byte aligned)
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    # $sp + 32 is unused, keeping alignment

    li      $v0, 0              # Initialize sum to 0
    li      $s0, 0              # Initialize index i = 0
    move    $s1, $a0            # Base address
    move    $s2, $a1            # Length

p_loop:
    beq     $s0, $s2, p_done    # If i == length, exit
    nop

    sll     $s3, $s0, 2         # i * 4
    addu    $s4, $s1, $s3       # Address of array[i]
    lw      $s5, 0($s4)         # Load array[i]
    addu    $v0, $v0, $s5       # Sum modulo 2^32 (addu ignores overflow)

    addi    $s0, $s0, 1         # i++
    j       p_loop
    nop

p_done:
    # Restore $s0-$s7
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 36

    jr      $ra
    nop