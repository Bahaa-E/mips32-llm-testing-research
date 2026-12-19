probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Initialize result to 0
    li      $v0, 0

    # Compare unsigned: if x == y, return 0
    beq     $a0, $a1, p_done
    nop

    # Compare unsigned: if x < y, return -1
    sltu    $s0, $a0, $a1
    beq     $s0, $zero, p_greater
    nop

    li      $v0, -1
    j       p_done
    nop

p_greater:
    # If x > y, return 1
    li      $v0, 1

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop