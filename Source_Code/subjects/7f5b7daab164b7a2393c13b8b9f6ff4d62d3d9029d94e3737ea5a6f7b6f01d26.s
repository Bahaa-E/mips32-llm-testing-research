probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $fp, 0($sp)
    move    $fp, $sp

    # Sort a0, a1, a2 into s0, s1, s2 (ascending)
    # Compare a0 and a1
    slt     $t0, $a0, $a1
    beq     $t0, $zero, p_swap01
    nop
    move    $s0, $a0
    move    $s1, $a1
    j       p_have01
    nop
p_swap01:
    move    $s0, $a1
    move    $s1, $a0
p_have01:

    # Compare s1 and a2
    slt     $t0, $s1, $a2
    beq     $t0, $zero, p_swap12
    nop
    move    $s2, $a2
    j       p_have12
    nop
p_swap12:
    move    $s2, $s1
    move    $s1, $a2
p_have12:

    # Compare s0 and s1 again (in case a2 was smallest)
    slt     $t0, $s0, $s1
    beq     $t0, $zero, p_swap01b
    nop
    j       p_have01b
    nop
p_swap01b:
    move    $t1, $s0
    move    $s0, $s1
    move    $s1, $t1
p_have01b:

    # Median is now in s1
    move    $v0, $s1

    lw      $fp, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $fp, 0
    jr      $ra
    nop