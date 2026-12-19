probe:
    # Preserve $s0 on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Initialize sum in $v0 and loop counter in $s0
    li      $v0, 0
    li      $s0, 0

p_loop:
    # Check if $s0 < $a1
    slt     $t0, $s0, $a1
    beq     $t0, $zero, p_done
    nop

    # Calculate address: base + (index * 4)
    sll     $t1, $s0, 2
    addu    $t1, $t1, $a0

    # Load word and add to sum
    lw      $t2, 0($t1)
    addu    $v0, $v0, $t2

    # Increment index
    addiu   $s0, $s0, 1
    j       p_loop
    nop

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop