probe:
    subu    $sp, $sp, 8          # Align stack to 8 bytes
    sw      $s0, 0($sp)          # Save $s0
    
    move    $v0, $zero           # Initialize count = 0
    move    $t0, $a0             # Copy argument to $t0
    li      $s0, 32              # Loop counter = 32

p_loop:
    beq     $s0, $zero, p_done   # If counter == 0, exit
    nop
    
    andi    $t1, $t0, 1          # Extract LSB
    addu    $v0, $v0, $t1        # Add to count
    srl     $t0, $t0, 1          # Shift right logical
    
    subu    $s0, $s0, 1          # Decrement counter
    j       p_loop               # Repeat
    nop

p_done:
    lw      $s0, 0($sp)          # Restore $s0
    addu    $sp, $sp, 8          # Restore stack
    jr      $ra                  # Return
    nop