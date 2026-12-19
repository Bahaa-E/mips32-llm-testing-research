probe:
    # Preserve registers
    subu    $sp, $sp, 32
    sw      $ra, 28($sp)
    sw      $s0, 24($sp)
    sw      $s1, 20($sp)
    sw      $s2, 16($sp)
    
    # Initialize
    move    $s0, $a0        # Base address
    move    $s1, $a1        # Length
    li      $s2, 0          # Running sum
    li      $t0, 0          # Index i = 0

p_loop:
    beq     $t0, $s1, p_done
    nop
    
    # Load item
    sll     $t1, $t0, 2     # i * 4
    addu    $t1, $t1, $s0
    lw      $t2, 0($t1)     # item
    
    # Check if positive (item > 0)
    blez    $t2, p_next
    nop
    
    # Call positive(item)
    move    $a0, $t2
    jal     positive
    nop
    
    # Add result to sum
    addu    $s2, $s2, $v0
    
p_next:
    addi    $t0, $t0, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s2
    
    # Restore registers
    lw      $s2, 16($sp)
    lw      $s1, 20($sp)
    lw      $s0, 24($sp)
    lw      $ra, 28($sp)
    addu    $sp, $sp, 32
    jr      $ra
    nop