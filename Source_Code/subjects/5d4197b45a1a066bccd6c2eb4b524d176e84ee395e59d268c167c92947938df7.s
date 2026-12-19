probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize k = 0, current power = 1
    li      $v0, 0
    li      $s0, 1
    
p_loop:
    # If current power >= x, we are done
    slt     $t0, $s0, $a0
    beq     $t0, $zero, p_done
    nop
    
    # k++
    addi    $v0, $v0, 1
    
    # current power *= 2 (shift left)
    sll     $s0, $s0, 1
    
    j       p_loop
    nop
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    jr      $ra
    nop