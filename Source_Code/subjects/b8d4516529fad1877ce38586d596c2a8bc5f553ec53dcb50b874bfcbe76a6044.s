probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $fp, 0($sp)
    move    $fp, $sp

    # Sort a0, a1, a2 into s0, s1, s2 (s0 <= s1 <= s2)
    move    $s0, $a0
    move    $s1, $a1
    move    $s2, $a2

    # Ensure s0 <= s1
    slt     $t0, $s0, $s1
    beq     $t0, $zero, p_swap01
     nop
    j       p_done01
     nop
p_swap01:
    move    $t0, $s0
    move    $s0, $s1
    move    $s1, $t0
p_done01:

    # Ensure s0 <= s2
    slt     $t0, $s0, $s2
    beq     $t0, $zero, p_swap02
     nop
    j       p_done02
     nop
p_swap02:
    move    $t0, $s0
    move    $s0, $s2
    move    $s2, $t0
p_done02:

    # Ensure s1 <= s2
    slt     $t0, $s1, $s2
    beq     $t0, $zero, p_swap12
     nop
    j       p_done12
     nop
p_swap12:
    move    $t0, $s1
    move    $s1, $s2
    move    $s2, $t0
p_done12:

    # Median is now in s1
    move    $v0, $s1

    lw      $fp, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
     nop