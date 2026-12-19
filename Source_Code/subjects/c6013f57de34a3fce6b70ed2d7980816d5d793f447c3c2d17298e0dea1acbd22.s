probe:
    # Save registers to stack
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    # Initialize: $v0 (max_run) = 0, $s0 (current_run) = 0
    li      $v0, 0
    li      $s0, 0
    
    # Handle empty array
    blez    $a1, p_done
    nop

    # $s1: index, $s2: last_val, $s3: current_val
    li      $s1, 0
    lw      $s2, 0($a0)
    li      $s0, 1
    li      $v0, 1
    addi    $s1, $s1, 1

p_loop:
    bge     $s1, $a1, p_done
    nop

    # Load current element
    sll     $t0, $s1, 2
    addu    $t0, $t0, $a0
    lw      $s3, 0($t0)

    # Compare with previous
    beq     $s3, $s2, p_match
    nop

    # No match: reset run
    li      $s0, 1
    move    $s2, $s3
    j       p_next
    nop

p_match:
    addi    $s0, $s0, 1
    # Update max if current > max
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0

p_next:
    addi    $s1, $s1, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop