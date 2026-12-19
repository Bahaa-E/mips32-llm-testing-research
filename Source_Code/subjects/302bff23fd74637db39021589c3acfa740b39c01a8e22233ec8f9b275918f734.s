probe:
    # Preserve necessary registers on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    li      $v0, 0          # Initialize result to 0
    li      $t0, 32         # Loop counter
    move    $t1, $a0        # Copy input to t1

p_loop:
    sll     $v0, $v0, 1     # Shift result left to make room
    andi    $t2, $t1, 1     # Extract LSB of input
    or      $v0, $v0, $t2   # Place LSB into result
    srl     $t1, $t1, 1     # Shift input right to process next bit
    
    subu    $t0, $t0, 1     # Decrement counter
    bne     $t0, $zero, p_loop
    nop                     # Explicit nop after branch

    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop                     # Explicit nop after jump