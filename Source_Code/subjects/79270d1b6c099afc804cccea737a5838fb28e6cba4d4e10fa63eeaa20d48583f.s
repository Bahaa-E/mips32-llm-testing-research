probe:
    # Preserve $s0-$s7
    subu    $sp, $sp, 36
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)

    # Initialize: $v0 (max_run) = 0, $s0 (current_run) = 0
    li      $v0, 0
    li      $s0, 0
    
    # Handle length 0
    blez    $a1, p_done
    nop

    # $s1 = index, $s2 = length
    li      $s1, 0
    move    $s2, $a1

    # Load first element
    lw      $s3, 0($a0)
    li      $s0, 1
    li      $v0, 1
    addi    $s1, $s1, 1

p_loop:
    bge     $s1, $s2, p_done
    nop

    # Load current element
    sll     $s4, $s1, 2
    addu    $s4, $s4, $a0
    lw      $s5, 0($s4)

    # Compare with previous ($s3)
    ble     $s5, $s3, p_reset
    nop

    # Strictly increasing: increment current_run
    addi    $s0, $s0, 1
    b       p_check_max
    nop

p_reset:
    li      $s0, 1

p_check_max:
    # Update max_run if current_run > max_run
    move    $s3, $s5
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0

p_next:
    addi    $s1, $s1, 1
    b       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop