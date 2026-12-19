probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Move arguments to s-registers for manipulation
    move    $s0, $a0
    move    $s1, $a1

    # Sort a0, a1 (s0, s1)
    slt     $t0, $s1, $s0
    beq     $t0, $zero, p_sort2
    nop
    move    $t2, $s0
    move    $s0, $s1
    move    $s1, $t2

p_sort2:
    # Sort a1, a2 (s1, a2)
    slt     $t0, $a2, $s1
    beq     $t0, $zero, p_sort3
    nop
    move    $t2, $s1
    move    $s1, $a2
    move    $a2, $t2

p_sort3:
    # Sort a0, a1 (s0, s1) again
    slt     $t0, $s1, $s0
    beq     $t0, $zero, p_done
    nop
    move    $t2, $s0
    move    $s0, $s1
    move    $s1, $t2

p_done:
    # Median is now in s1
    move    $v0, $s1

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop