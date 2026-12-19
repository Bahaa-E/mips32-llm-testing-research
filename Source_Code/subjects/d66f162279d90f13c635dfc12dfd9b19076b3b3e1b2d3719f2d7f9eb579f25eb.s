probe:
    # Preserve $s0-$s7
    subu    $sp, $sp, 36
    sw      $ra, 32($sp)
    sw      $s0, 28($sp)
    sw      $s1, 24($sp)
    sw      $s2, 20($sp)
    sw      $s3, 16($sp)
    sw      $s4, 12($sp)
    sw      $s5, 8($sp)
    sw      $s6, 4($sp)
    sw      $s7, 0($sp)

    # Initialize: $v0 (max run), $s0 (current run), $s1 (index), $s2 (length)
    li      $v0, 0
    li      $s0, 0
    li      $s1, 0
    move    $s2, $a1

    # Handle empty array
    blez    $s2, p_done
    nop

    # Start with run of 1
    li      $s0, 1
    li      $v0, 1
    li      $s1, 1

p_loop:
    # If index >= length, finish
    bge     $s1, $s2, p_done
    nop

    # Load current and previous
    sll     $t0, $s1, 2
    addu    $t0, $t0, $a0
    lw      $t1, 0($t0)      # arr[i]
    lw      $t2, -4($t0)     # arr[i-1]

    # Check strictly increasing
    ble     $t1, $t2, p_reset
    nop

    # Increment current run
    addi    $s0, $s0, 1
    b       p_check_max
    nop

p_reset:
    li      $s0, 1

p_check_max:
    # Update max if current > max
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0

p_next:
    addi    $s1, $s1, 1
    b       p_loop
    nop

p_done:
    # Restore registers
    lw      $s7, 0($sp)
    lw      $s6, 4($sp)
    lw      $s5, 8($sp)
    lw      $s4, 12($sp)
    lw      $s3, 16($sp)
    lw      $s2, 20($sp)
    lw      $s1, 24($sp)
    lw      $s0, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop