probe:
    # Preserve $s0 on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Carry out logic: 
    # If the result is less than either operand (unsigned), 
    # an overflow/carry occurred.
    sltu    $s0, $v0, $a0
    
    # If $v0 < $a0, $s0 is 1. 
    # If $v0 >= $a0, check if $v0 < $a1 (only possible if $a0 was 0).
    # Actually, the simplest way to get carry out of a+b:
    # (a + b) < a  => carry
    move    $v1, $s0
    
    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Move carry to $v0 (or keep $v0 as sum and return carry in $v1)
    # The prompt asks to return the carry out. 
    # Assuming return carry in $v0 as requested:
    move    $v0, $v1
    
    jr      $ra
    nop