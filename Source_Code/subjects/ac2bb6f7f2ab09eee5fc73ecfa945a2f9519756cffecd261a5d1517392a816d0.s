probe:
    subu    $sp, $sp, 8          # Align stack to 8 bytes
    sw      $s0, 0($sp)          # Save $s0
    
    move    $v0, $zero           # Initialize count = 0
    move    $s0, $a0             # Copy argument to $s0
    li      $t0, 32              # Loop counter = 32

p_loop:
    beq     $t0, $zero, p_done   # If counter == 0, exit
    nop
    
    andi    $t1, $s0, 1          # Get LSB
    addu    $v0, $v0, $t1        # Add LSB to count
    srl     $s0, $s0, 1          # Shift right by 1
    
    subu    $t0, $t0, 1          # Decrement counter
    j       p_loop               # Repeat
    nop

p_done:
    lw      $s0, 0($sp)          # Restore $s0
    addu    $sp, $sp, 8          # Restore stack
    jr      $ra                  # Return
    nop