probe:
    # Save $s0 to preserve it
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value
    move    $t0, $a0
    bgez    $t0, p_abs_done
    nop
    subu    $t0, $zero, $t0
p_abs_done:

    # Initialize count
    li      $v0, 1
    
    # If abs(x) < 10, return 1
    li      $t1, 10
    bltu    $t0, $t1, p_exit
    nop

p_loop:
    # Divide by 10
    divu    $t0, $t1
    mflo    $t0
    
    # Increment count
    addiu   $v0, $v0, 1
    
    # Loop if quotient >= 10
    bgeu    $t0, $t1, p_loop
    nop

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop