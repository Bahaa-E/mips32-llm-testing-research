probe:
    # Save registers to stack
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    # Initialize
    move    $v0, $zero      # count = 0
    move    $t0, $a0        # t0 = input word

p_loop:
    beq     $t0, $zero, p_done
    nop
    
    # Brian Kernighan's algorithm: n = n & (n - 1)
    subu    $t1, $t0, 1
    and     $t0, $t0, $t1
    
    addiu   $v0, $v0, 1
    j       p_loop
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
    addu    $sp, $sp, 32
    
    jr      $ra
    nop