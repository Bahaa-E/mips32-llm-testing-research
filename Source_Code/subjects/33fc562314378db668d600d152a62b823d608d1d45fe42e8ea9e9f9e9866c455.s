probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $fp, 0($sp)
    move    $fp, $sp

    # Sort a0, a1, a2 into t0 <= t1 <= t2
    move    $t0, $a0
    move    $t1, $a1
    move    $t2, $a2

    # If t0 > t1, swap t0 and t1
    slt     $t3, $t0, $t1
    beq     $t3, $zero, p_skip01
     nop
    move    $t3, $t0
    move    $t0, $t1
    move    $t1, $t3
p_skip01:
    # If t0 > t2, swap t0 and t2
    slt     $t3, $t0, $t2
    beq     $t3, $zero, p_skip02
     nop
    move    $t3, $t0
    move    $t0, $t2
    move    $t2, $t3
p_skip02:
    # If t1 > t2, swap t1 and t2
    slt     $t3, $t1, $t2
    beq     $t3, $zero, p_skip12
     nop
    move    $t3, $t1
    move    $t1, $t2
    move    $t2, $t3
p_skip12:

    # Median is t1
    move    $v0, $t1

    lw      $fp, 0($fp)
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
     nop