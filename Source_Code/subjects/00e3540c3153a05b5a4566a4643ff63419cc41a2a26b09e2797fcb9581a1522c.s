probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $fp, 0($sp)
    move    $fp, $sp

    # Sort a0, a1, a2 into s0, s1, s2 (s0 <= s1 <= s2)
    move    $s3, $a0
    move    $s4, $a1
    move    $s5, $a2

    # If a0 > a1, swap
    slt     $t0, $s3, $s4
    beq     $t0, $zero, p_swap01
    nop
    j       p_done01
    nop
p_swap01:
    move    $t0, $s3
    move    $s3, $s4
    move    $s4, $t0
p_done01:

    # If a1 > a2, swap
    slt     $t0, $s4, $s5
    beq     $t0, $zero, p_swap12
    nop
    j       p_done12
    nop
p_swap12:
    move    $t0, $s4
    move    $s4, $s5
    move    $s5, $t0
p_done12:

    # If a0 > a1 again, swap (second pass for full sort)
    slt     $t0, $s3, $s4
    beq     $t0, $zero, p_swap01b
    nop
    j       p_done01b
    nop
p_swap01b:
    move    $t0, $s3
    move    $s3, $s4
    move    $s4, $t0
p_done01b:

    # Median is s1
    move    $v0, $s4

    lw      $fp, 0($fp)
    lw      $ra, 4($fp)
    move    $sp, $fp
    jr      $ra
    nop