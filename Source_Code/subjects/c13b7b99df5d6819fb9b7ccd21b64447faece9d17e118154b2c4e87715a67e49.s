probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Initialize: $v0 (max run), $s0 (current run), $s1 (previous value)
    li      $v0, 0
    li      $s0, 0
    
    # Check if length is 0
    blez    $a1, p_done
    nop

    # Load first element
    lw      $s1, 0($a0)
    li      $s0, 1
    li      $v0, 1
    
    # Loop setup
    li      $t0, 1          # index i = 1
p_loop:
    bge     $t0, $a1, p_done
    nop

    # Load current element
    sll     $t1, $t0, 2     # offset = i * 4
    addu    $t1, $t1, $a0
    lw      $t2, 0($t1)     # current value

    # Compare with previous
    bne     $t2, $s1, p_reset
    nop

    # Increment current run
    addi    $s0, $s0, 1
    b       p_check_max
    nop

p_reset:
    move    $s1, $t2
    li      $s0, 1

p_check_max:
    # Update global max if current run is larger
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