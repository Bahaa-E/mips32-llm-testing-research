probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    move    $t0, $a0         # $t0 = input value
    li      $t1, 0           # $t1 = result (reversed)
    li      $t2, 32          # $t2 = loop counter

p_loop:
    sll     $t1, $t1, 1      # Shift result left
    andi    $t3, $t0, 1      # Get LSB of input
    or      $t1, $t1, $t3    # Add LSB to result
    srl     $t0, $t0, 1      # Shift input right
    subu    $t2, $t2, 1      # Decrement counter
    bne     $t2, $zero, p_loop
    nop                      # Explicit nop after branch

    move    $v0, $t1         # Return result
    
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    jr      $ra              # Return to caller
    nop                      # Explicit nop after jump