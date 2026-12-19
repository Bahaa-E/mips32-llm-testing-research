probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Initialize: $v0 (max_run) = 0, $s0 (current_run) = 0
    li      $v0, 0
    li      $s0, 0

    # Check length
    blez    $a1, p_done
    nop

    # Initialize loop: $t0 (index) = 0, $t1 (prev_val)
    li      $t0, 0
    lw      $t1, 0($a0)
    li      $s0, 1
    li      $v0, 1
    addi    $t0, $t0, 1

p_loop:
    bge     $t0, $a1, p_done
    nop

    # Load current element
    sll     $t2, $t0, 2
    addu    $t2, $t2, $a0
    lw      $t3, 0($t2)

    # Compare with previous
    ble     $t3, $t1, p_reset
    nop

    # Increment current run
    addi    $s0, $s0, 1
    b       p_update_max
    nop

p_reset:
    li      $s0, 1

p_update_max:
    # Update max if current > max
    move    $t1, $t3
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0

p_next:
    addi    $t0, $t0, 1
    b       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop