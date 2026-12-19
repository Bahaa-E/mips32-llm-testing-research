probe:
    # Preserve necessary registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Move arguments to s-registers for manipulation
    move    $s0, $a0
    move    $s1, $a1

    # Sort a0, a1, a2 (using bubble sort logic for 3 elements)
    # Compare a0 and a1
    slt     $t0, $s1, $s0
    beq     $t0, $zero, p_skip1
    nop
    move    $t1, $s0
    move    $s0, $s1
    move    $s1, $t1
p_skip1:

    # Compare a1 and a2
    slt     $t0, $a2, $s1
    beq     $t0, $zero, p_skip2
    nop
    move    $t1, $s1
    move    $s1, $a2
    move    $a2, $t1
p_skip2:

    # Compare a0 and a1 again
    slt     $t0, $s1, $s0
    beq     $t0, $zero, p_skip3
    nop
    move    $t1, $s0
    move    $s0, $s1
    move    $s1, $t1
p_skip3:

    # The median is now in $s1
    move    $v0, $s1

    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop