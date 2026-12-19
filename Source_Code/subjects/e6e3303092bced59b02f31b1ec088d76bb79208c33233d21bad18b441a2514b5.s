probe:
    subu    $sp, $sp, 8          # Allocate stack space (8-byte aligned)
    sw      $s0, 0($sp)          # Preserve $s0
    
    move    $v0, $zero           # Initialize count = 0
    move    $t0, $a0             # Copy argument to $t0
    li      $t1, 32              # Loop counter = 32

p_loop:
    beq     $t1, $zero, p_done   # If counter == 0, exit
    nop
    
    andi    $t2, $t0, 1          # Extract LSB
    addu    $v0, $v0, $t2        # Add to count
    srl     $t0, $t0, 1          # Shift right logical
    subu    $t1, $t1, 1          # Decrement counter
    j       p_loop               # Repeat
    nop

p_done:
    lw      $s0, 0($sp)          # Restore $s0
    addu    $sp, $sp, 8          # Deallocate stack
    jr      $ra                  # Return
    nop