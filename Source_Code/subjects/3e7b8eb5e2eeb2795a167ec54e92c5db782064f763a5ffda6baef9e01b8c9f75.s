probe:
    # Save $s0 to preserve it (used to store the median)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Move arguments to temporary registers for sorting
    move    $t0, $a0
    move    $t1, $a1
    move    $t2, $a2

    # Sort $t0, $t1, $t2 using a simple network
    # Compare $t0 and $t1
    slt     $t3, $t1, $t0
    beq     $t3, $zero, p_skip1
    nop
    move    $t4, $t0
    move    $t0, $t1
    move    $t1, $t4
p_skip1:

    # Compare $t0 and $t2
    slt     $t3, $t2, $t0
    beq     $t3, $zero, p_skip2
    nop
    move    $t4, $t0
    move    $t0, $t2
    move    $t2, $t4
p_skip2:

    # Compare $t1 and $t2
    slt     $t3, $t2, $t1
    beq     $t3, $zero, p_skip3
    nop
    move    $t4, $t1
    move    $t1, $t2
    move    $t2, $t4
p_skip3:

    # After sorting, $t1 holds the median
    move    $v0, $t1

    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop