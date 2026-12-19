probe:
    # Preserve $s0 on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Calculate carry out:
    # If (sum < a0) or (sum < a1), a carry occurred (unsigned overflow)
    sltu    $s0, $v0, $a0
    
    # If $s0 is 0, check against $a1 (in case $a0 was 0)
    bne     $s0, $zero, p_done
    nop
    sltu    $s0, $v0, $a1
    nop

p_done:
    # Move carry to $v1 (or return it in $v1 as per standard convention)
    # The prompt asks to return the carry out. 
    # Usually, $v0 is the result, $v1 is the carry.
    move    $v1, $s0

    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop