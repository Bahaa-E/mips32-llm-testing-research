probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Initialize counter to 0
    li      $s0, 0          # Initialize index i = 0

p_loop:
    beq     $s0, $a2, p_done
    nop

    # Calculate offsets: index * 4
    sll     $t0, $s0, 2
    
    # Load words from arrays
    addu    $t1, $a0, $t0
    lw      $t2, 0($t1)
    addu    $t3, $a1, $t0
    lw      $t4, 0($t3)

    # Compare elements
    bne     $t2, $t4, p_next
    nop

    # Increment counter if equal
    addi    $v0, $v0, 1

p_next:
    addi    $s0, $s0, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    
    jr      $ra
    nop