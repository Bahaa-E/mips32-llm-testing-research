probe:
    # Save $s0 to stack to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Compare unsigned $a0 and $a1
    # If $a0 < $a1, set $s0 to -1
    # If $a0 == $a1, set $s0 to 0
    # If $a0 > $a1, set $s0 to 1

    li      $s0, 0          # Default result: 0
    beq     $a0, $a1, p_done
    nop

    sltu    $t0, $a0, $a1   # $t0 = 1 if $a0 < $a1
    beq     $t0, $zero, p_greater
    nop

    li      $s0, -1         # $a0 < $a1
    j       p_done
    nop

p_greater:
    li      $s0, 1          # $a0 > $a1

p_done:
    move    $v0, $s0        # Move result to return register
    lw      $s0, 0($sp)     # Restore $s0
    addu    $sp, $sp, 8
    jr      $ra
    nop