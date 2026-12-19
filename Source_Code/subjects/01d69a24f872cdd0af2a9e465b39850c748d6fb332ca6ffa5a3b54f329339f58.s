probe:
    # Preserve registers
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    
    # Initialize
    move    $s0, $a0        # Base address
    move    $s1, $a1        # Length
    li      $s2, 0          # Running sum
    li      $t0, 0          # Index i = 0

p_loop:
    bge     $t0, $s1, p_done
    nop
    
    # Load array element
    sll     $t1, $t0, 2     # i * 4
    addu    $t1, $t1, $s0
    lw      $a0, 0($t1)
    
    # Call magnitude(item)
    jal     magnitude
    nop
    
    # Accumulate result
    addu    $s2, $s2, $v0
    
    # Increment index
    addi    $t0, $t0, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s2
    
    # Restore registers
    lw      $s2, 8($sp)
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    
    jr      $ra
    nop